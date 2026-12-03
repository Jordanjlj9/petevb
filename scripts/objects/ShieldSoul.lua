-- Green SOUL with a shield, used by Pete's shield attacks ("Lock and loaded", "Ready. Aim. FIRE!",
-- the noise, the horse and the finale stage).
-- The SOUL stays put in the middle of the box. Arrow keys (diagonals too) turn the shield,
-- which swings smoothly to the new direction. A thin green octagon shows the shield's reach.
-- Bullets with `shieldable = true` are blocked when the shield faces them (see PeteShot).
---@class ShieldSoul : Soul
local ShieldSoul, super = Class(Soul)

---@param half_arc boolean draw only the half of the reach outline on the shield's side (horse attack)
function ShieldSoul:init(x, y, half_arc)
    super.init(self, x, y, { 0, 1, 0 })
    self.half_arc = half_arc

    self.radius = 59        -- distance from the SOUL to the shield
    self.shield_len = 70    -- length of the shield line
    self.angle = -math.pi / 2
    self.target_angle = self.angle
    self.flash_timer = 0
end

function ShieldSoul:doMovement()
    -- The SOUL itself never moves; read the arrow keys for the shield instead.
    local dx, dy = 0, 0
    if Input.down("left") then dx = dx - 1 end
    if Input.down("right") then dx = dx + 1 end
    if Input.down("up") then dy = dy - 1 end
    if Input.down("down") then dy = dy + 1 end
    if dx ~= 0 or dy ~= 0 then
        self.target_angle = math.atan2(dy, dx)
    end
end

function ShieldSoul:update()
    super.update(self)
    -- Swing toward the target angle along the shortest way round
    local diff = MathUtils.angleDiff(self.target_angle, self.angle)
    local step = 0.45 * DTMULT
    if math.abs(diff) <= step then
        self.angle = self.target_angle
    else
        self.angle = self.angle + (diff > 0 and step or -step)
    end
    if self.flash_timer > 0 then
        self.flash_timer = self.flash_timer - DTMULT
    end
    if self.pulse and self.pulse > 0 then self.pulse = math.max(0, self.pulse - DT) end
    if self.broken_timer and self.broken_timer > 0 then
        self.broken_timer = self.broken_timer - DT
    end
    -- [Z] works on the big green shell only, and only once it's got inside the shield's ring
    -- with the shield turned away (it can't be sent back, only burst). Once it's up against the
    -- shield, [Z] does nothing.
    if Input.pressed("confirm") then
        local b = self:closestShell()
        if b then self:greenShatter(b) end
    end
end

--- The big green shell that's inside the shield's ring and closing on the SOUL, if there is one.
function ShieldSoul:closestShell()
    local best, bd = nil, math.huge
    for _, b in ipairs(Game.stage:getObjects(Bullet)) do
        -- the big green shell before it gets through, or a green cartridge pushing through the
        -- shield ([Z] bursts either once it's right on the SOUL)
        local candidate = (b.is_big and not b.pushing) or (b.green and b.pushing)
        if candidate and not b.dissolving and not b.reflected and not b:isRemoved()
            and b.collidable ~= false then
            local d = b.frontDist and b:frontDist(self) or MathUtils.dist(self.x, self.y, b.x, b.y)
            if d < self.radius + 6 and d < bd then best, bd = b, d end
        end
    end
    return best
end

--- [Z] on a bullet right at the SOUL: it flashes pale and bursts into bits, harmlessly.
function ShieldSoul:greenShatter(b)
    b.dissolving = true
    b.pushing = false
    b.collidable = false
    b.physics.speed = 0
    b.physics.speed_x, b.physics.speed_y = 0, 0
    self.green_push = nil
    Assets.playSound("bell_bounce_short")
    Game.battle.timer:after(1 / 30, function() Assets.playSound("break2") end)
    if b.shatter then
        b:shatter()
    else
        b:setColor(0.85, 1, 0.85)
        Game.battle.timer:tween(0.15, b, { scale_x = b.scale_x * 1.5, scale_y = b.scale_y * 1.5 })
        b:fadeOutAndRemove(0.15)
    end
end

--- Whether a bullet at (x, y) is stopped by the shield: anywhere the drawn shield covers (its ends
--- are about 46 and 50 degrees either side of where it points), plus a little for the bullet's size.
function ShieldSoul:blocks(x, y)
    local a = MathUtils.angle(self.x, self.y, x, y)
    local diff = MathUtils.angleDiff(a, self.angle)
    return diff > -math.rad(50) and diff < math.rad(54)
end

function ShieldSoul:onBlock()
    self.flash_timer = 2
    Assets.playSound("bell", 0.6)
end

--- A shot the shield stops. In the video it doesn't vanish on contact: it sits against the shield for
--- a couple of frames while the shield line flashes red, the bell rings 2 frames after contact and
--- the shot disappears right after (intro 63.37 contact, 63.43 bell, 63.47 gone; part 2 the same).
function ShieldSoul:catchBullet(b)
    if b.caught then return end
    b.caught = true
    b.collidable = false
    b.active = false -- frozen against the shield
    self.flash_timer = 3
    Game.battle.timer:after(2 / 30, function()
        self.flash_timer = math.max(self.flash_timer, 1)
        Game.battle.timer:after(1 / 60, function()
            if not b:isRemoved() then b:remove() end
        end)
    end)
    -- (battle, full video 200.17 first block on screen, 200.67 its bell) in the fight the bells
    -- are heard about half a second after the shots hit the shield
    Game.battle.timer:after(0.5, function() Assets.playSound("bell", 0.6) end)
end

--- Green bullets (video): the shield can't stop them. Against the shield they slow right down,
--- the shield flickers and goes grey, and they push through and hit. If one touches the SOUL itself
--- (shield turned away), it bounces back off the SOUL and can't hurt anyone after that.
function ShieldSoul:greenPush(bullet)
    if bullet.pushing then return end
    self:onBlock()
    bullet.pushing = true
    bullet.push_time = 0
    bullet.physics.speed = 0
    bullet.physics.speed_x, bullet.physics.speed_y = 0, 0
    -- creep from the shield to the SOUL in about 1.4 s
    local dx, dy = self.x - bullet.x, self.y - bullet.y
    bullet.push_dir = math.atan2(dy, dx)
    bullet.push_speed = 0.7
    self.green_push = bullet
end

function ShieldSoul:greenBounce(bullet)
    Assets.playSound("bell", 0.8)
    self.pulse = 0.2
    bullet.reflected = true
    bullet.collidable = false
    local d = math.atan2(bullet.y - self.y, bullet.x - self.x)
    bullet.physics.speed = 10
    bullet.physics.direction = d
    bullet.physics.speed_x, bullet.physics.speed_y = 0, 0
    bullet.remove_offscreen = true
end

--- The shield gave way to a big green shell (it went grey and the shell got through): it stays
--- grey for the rest of the attack (part 2, 35.6 on).
function ShieldSoul:shieldGiveOut()
    self.broken_timer = 2.5
end

--- How grey the shield is while a green bullet pushes through it (0 = normal blue). Recording
--- (part 2): blue while the shell sits against it; from 0.77 s it flickers grey/blue every couple
--- of frames as the shell creeps in; from 1.13 s it's grey.
function ShieldSoul:getGrey()
    if self.broken_timer and self.broken_timer > 0 then return 1 end
    local b = self.green_push
    if not b or b:isRemoved() or not b.pushing then return 0 end
    local t = b.push_time or 0
    if b.is_big then
        if t >= 1.13 then return 1 end
        if t >= 0.77 then return (math.floor((t - 0.77) * 15) % 2 == 0) and 1 or 0 end
        return 0
    end
    if t >= 1.0 then return 1 end
    if t >= 0.8 then return (math.floor(t * 15) % 2 == 0) and 1 or 0 end
    return 0
end

local function rot(a, u, v)
    local c, sn = math.cos(a), math.sin(a)
    return u * c - v * sn, u * sn + v * c
end

function ShieldSoul:draw()
    love.graphics.setLineStyle("rough")
    -- Reach ring: a thin 12-sided ring (only the half on the shield's side for the horse attack)
    love.graphics.setLineWidth(1)
    Draw.setColor(0, 0.69, 0, 1)
    local r = self.radius - 4
    local pts = {}
    if self.half_arc then
        for i = -3, 3 do
            local a = self.angle + i * (math.pi / 6)
            table.insert(pts, math.cos(a) * r)
            table.insert(pts, math.sin(a) * r)
        end
    else
        for i = 0, 12 do
            local a = i * (math.pi / 6)
            table.insert(pts, math.cos(a) * r)
            table.insert(pts, math.sin(a) * r)
        end
    end
    love.graphics.line(pts)

    -- Shield: a long line plus a shorter one meeting it at one end (a thin wedge)
    local k = self.radius / 59
    local ax, ay = rot(self.angle, 59 * k, -62 * k)
    local bx, by = rot(self.angle, 59 * k, 69 * k)
    local cx, cy = rot(self.angle, 35 * k, -23 * k)
    love.graphics.setLineWidth(4)
    if self:getGrey() > 0 then Draw.setColor(0.55, 0.55, 0.55, 1) else Draw.setColor(0.2, 0.2, 0.9, 1) end
    love.graphics.line(cx, cy, bx, by)
    if self.flash_timer > 0 and self:getGrey() == 0 then Draw.setColor(1, 0, 0, 1) end
    love.graphics.line(ax, ay, bx, by)
    love.graphics.setLineWidth(1)
    Draw.setColor(1, 1, 1, 1)

    -- the SOUL pulses (bigger and paler) when a green bullet bounces off it (r3 130.0, 136.0)
    if self.pulse and self.pulse > 0 and self.sprite then
        local k = self.pulse / 0.2
        local tex = self.sprite.texture
        if tex then
            Draw.setColor(0.45, 0.85, 0.45, 0.9 * k)
            local sc = (self.sprite.scale_x or 1) * (1 + 0.6 * k)
            Draw.draw(tex, 0, 0, 0, sc, sc, tex:getWidth() / 2, tex:getHeight() / 2)
            Draw.setColor(1, 1, 1, 1)
        end
    end

    super.draw(self)
end

return ShieldSoul
