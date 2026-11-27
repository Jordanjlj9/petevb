-- Green SOUL with a shield, used by Pete's "Lock and loaded" attack.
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
end

--- Whether a bullet at (x, y) is stopped by the shield.
function ShieldSoul:blocks(x, y)
    local a = MathUtils.angle(self.x, self.y, x, y)
    return math.abs(MathUtils.angleDiff(a, self.angle)) < math.rad(30)
end

function ShieldSoul:onBlock()
    self.flash_timer = 2
    Assets.playSound("bell", 0.6)
end

--- Green bullets don't vanish on the shield: they bounce back the way they came (mirrored off the
--- shield) and can't hurt anyone after that. Unblocked, they hit like any other bullet.
function ShieldSoul:reflect(bullet)
    self:onBlock()
    bullet.reflected = true
    bullet.collidable = false
    local nx, ny = math.cos(self.angle), math.sin(self.angle)
    local vx, vy = bullet.physics.speed_x or 0, bullet.physics.speed_y or 0
    if (bullet.physics.speed or 0) ~= 0 then
        local d = bullet.physics.direction or 0
        vx = vx + math.cos(d) * bullet.physics.speed
        vy = vy + math.sin(d) * bullet.physics.speed
    end
    local dot = vx * nx + vy * ny
    if dot > 0 then dot = -dot end -- only bounce bullets moving into the shield
    local rx, ry = vx - 2 * dot * nx, vy - 2 * dot * ny
    local speed = math.max(6, math.sqrt(rx * rx + ry * ry))
    bullet.physics.speed = speed
    bullet.physics.direction = math.atan2(ry, rx)
    bullet.physics.speed_x, bullet.physics.speed_y = 0, 0
    bullet.remove_offscreen = true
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
    Draw.setColor(0.2, 0.2, 0.9, 1)
    love.graphics.line(cx, cy, bx, by)
    if self.flash_timer > 0 then Draw.setColor(1, 0, 0, 1) end
    love.graphics.line(ax, ay, bx, by)
    love.graphics.setLineWidth(1)
    Draw.setColor(1, 1, 1, 1)

    super.draw(self)
end

return ShieldSoul
