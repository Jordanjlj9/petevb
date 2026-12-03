-- What the marionette horse spits (part 3, 74.6-86.0, measured at 15-30 fps):
--
-- "pellet": white balls, three at a time, that drop out of its open jaw dim grey and brighten as
-- they go. They set off slowly (~110 px/s) the way its head is pointing (down and left when it's
-- low, up and left when it's high) and curve round onto the SOUL, speeding up (~270 px/s by the
-- time they reach the box). The shield knocks them away (they bounce off and fade); otherwise
-- they hit.
--
-- "apple": the green apple (76.97). It comes out of the jaw with a pale glow, floats over to the
-- SOUL at ~300 px/s and doesn't hurt: it bounces off the SOUL (with a big pale flash) out to the
-- right and falls back onto it, twice, higher the second time (+95 px in 0.3 s, then +120 px in
-- 0.33 s); the third time it's sent flying straight back into the horse (79.17-79.4) in a green
-- streak, and the horse gets torn up. The shield doesn't stop it.
local Spit, super = Class(Bullet)

-- pellets
local P_SPEED0, P_ACCEL, P_SPEED_MAX = 110, 320, 300   -- px/s, px/s^2, px/s
local P_TURN = 1.7                                     -- rad/s towards the SOUL
-- spat pellets: out to their spot by 0.55 s (slowing all the way), still until 0.75 s
local SPIT_STOP, SPIT_HOME = 0.55, 0.75
-- apple: it drifts off slowly and speeds up (~75 px/s, then 300+; mouth to SOUL in 0.8 s)
local A_SPEED0, A_ACCEL, A_SPEED_MAX = 60, 600, 420
local BOUNCES = { { up = 95, time = 0.30 }, { up = 120, time = 0.33 } }
local LAUNCH_TIME = 0.23

---@param kind string "pellet" or "apple"
function Spit:init(x, y, dir, kind, opts)
    opts = opts or {}
    if kind == "apple" then
        super.init(self, x, y, "bullets/green_orb")
        self:setScale(2)
        self.damage = 0
        self.collidable = false
        self.is_green = true
        self.alpha = 0
        self.glow = 1
        self.state = "out"
    else
        super.init(self, x, y)
        self.width, self.height = 12, 12
        self.collider = CircleCollider(self, 0, 0, 4)
        self.damage = 16
        self.bullet_shaped = false
        self.speed = (opts.speed or P_SPEED0)
        self.accel = opts.accel or P_ACCEL
        self.max_speed = opts.max_speed or P_SPEED_MAX
        self.turn = opts.turn or P_TURN
        self.dir = dir
        self.shade = 0.37
        -- "hover": (video F 432.3-441.2, tracked ball by ball) it flies out to a spot just off the
        -- box's top or bottom right corner, fast at first and slowing to a stop there (~0.55 s),
        -- hangs a moment, then picks up speed towards the SOUL
        self.hover = opts.hover
        self.sx, self.sy = x, y
    end
    self.kind = kind
    self.remove_offscreen = false
    self.life = 0
end

function Spit:update()
    self.life = self.life + DT
    if self.kind == "apple" then
        self:updateApple()
    else
        self:updatePellet()
    end
    super.update(self)
    if self.life > 9 then self:remove() end
end

function Spit:updatePellet()
    local soul = Game.battle.soul
    if self.knocked then
        -- knocked away by the shield: it flies off and fades
        self.x = self.x + math.cos(self.dir) * 260 * DT
        self.y = self.y + math.sin(self.dir) * 260 * DT
        self.alpha = self.alpha - DT * 3
        if self.alpha <= 0 then self:remove() end
        return
    end
    -- dim grey out of the jaw, white within half a second
    self.shade = math.min(1, (self.shade or 1) + DT * 1.4)
    if self.hover and self.life < SPIT_HOME then
        local k = math.min(1, self.life / SPIT_STOP)
        k = 1 - (1 - k) * (1 - k)
        self.x = self.sx + (self.hover[1] - self.sx) * k
        self.y = self.sy + (self.hover[2] - self.sy) * k
        self.speed = 0
        if soul then self.dir = MathUtils.angle(self.x, self.y, soul.x, soul.y) end
        self:checkShield(soul)
        return
    end
    if soul then
        local want = MathUtils.angle(self.x, self.y, soul.x, soul.y)
        local diff = MathUtils.angleDiff(want, self.dir)
        local step = self.turn * DT
        self.dir = self.dir + MathUtils.clamp(diff, -step, step)
        if self:checkShield(soul) then return end
    end
    self.speed = math.min(self.max_speed, self.speed + self.accel * DT)
    self.x = self.x + math.cos(self.dir) * self.speed * DT
    self.y = self.y + math.sin(self.dir) * self.speed * DT
end

--- The shield knocks it away (it bounces off the face and fades). True if it did.
function Spit:checkShield(soul)
    if soul and soul.blocks and MathUtils.dist(self.x, self.y, soul.x, soul.y) <= soul.radius + 6
        and soul:blocks(self.x, self.y) then
        soul:onBlock()
        local n = soul.angle
        local vx, vy = math.cos(self.dir), math.sin(self.dir)
        local nx, ny = math.cos(n), math.sin(n)
        local dot = vx * nx + vy * ny
        self.dir = math.atan2(vy - 2 * dot * ny, vx - 2 * dot * nx)
        self.knocked = true
        self.collidable = false
        return true
    end
    return false
end

function Spit:updateApple()
    local soul = Game.battle.soul
    local sx, sy = self.x, self.y
    if soul then sx, sy = soul.x, soul.y end
    if self.state == "out" then
        -- (76.97-77.2) it comes out of the jaw glowing pale
        self.alpha = math.min(1, self.alpha + DT * 6)
        self.glow = math.max(0, self.glow - DT * 4)
        if self.life > 0.1 then self.state = "fly"; self.fly_speed = A_SPEED0 end
    elseif self.state == "fly" then
        local d = MathUtils.dist(self.x, self.y, sx, sy)
        if d <= 10 then
            self:touch(soul)
        else
            local a = MathUtils.angle(self.x, self.y, sx, sy)
            self.fly_speed = math.min(A_SPEED_MAX, self.fly_speed + A_ACCEL * DT)
            local step = math.min(d, self.fly_speed * DT)
            self.x = self.x + math.cos(a) * step
            self.y = self.y + math.sin(a) * step
        end
    elseif self.state == "bounce" then
        -- thrown up and away to the right of the SOUL, falling back onto it
        self.bt = self.bt + DT
        self.off = self.off + self.v * DT
        self.v = self.v - self.g * DT
        self.x, self.y = sx + 10 + math.max(0, self.off), sy
        if self.off <= 0 and self.v < 0 then
            self:touch(soul)
        end
    elseif self.state == "launch" then
        -- (79.17) straight back into the horse
        local horse = self.horse
        local tx, ty = self.tx, self.ty
        if horse and not horse:isRemoved() then tx, ty = horse:getMouth() end
        self.lt = self.lt + DT
        local k = math.min(1, self.lt / LAUNCH_TIME)
        self.x = self.lx + (tx - self.lx) * k
        self.y = self.ly + (ty - self.ly) * k
        -- streak
        if math.floor(self.lt * 60) % 1 == 0 then
            local ghost = Sprite("bullets/green_orb", self.x, self.y)
            ghost:setOrigin(0.5, 0.5)
            ghost:setScale(2.4, 1.6)
            ghost.rotation = MathUtils.angle(self.lx, self.ly, tx, ty)
            ghost:setColor(0.7, 1, 0.7)
            ghost.alpha = 0.5
            ghost.layer = self.layer - 0.01
            Game.battle:addChild(ghost)
            ghost:fadeOutAndRemove(0.25)
        end
        if k >= 1 then
            if self.on_hit then self.on_hit() end
            self:remove()
        end
    end
end

--- The apple lands on the SOUL: a big pale flash, then it's thrown back up (or, the third time,
--- sent flying into the horse).
function Spit:touch(soul)
    self.touches = (self.touches or 0) + 1
    Assets.playSound("bell", 0.8)
    if soul then
        soul.pulse = 0.2
        local flash = Sprite("bullets/green_orb", soul.x + 6, soul.y)
        flash:setOrigin(0.5, 0.5)
        flash:setScale(3)
        flash:setColor(0.85, 1, 0.85)
        flash.alpha = 0.8
        flash.layer = self.layer + 0.01
        Game.battle:addChild(flash)
        flash:fadeOutAndRemove(0.15)
    end
    local b = BOUNCES[self.touches]
    if b then
        self.state = "bounce"
        self.bt = 0
        self.off = 0
        -- up `b.up` px at `b.time`: v0 = 2h/t, g = v0/t
        self.v = 2 * b.up / b.time
        self.g = self.v / b.time
    else
        self.state = "launch"
        self.lt = 0
        self.lx, self.ly = self.x, self.y
        self.tx, self.ty = self.x + 300, self.y - 80
        Assets.playSound("bigcut", 0.6)
    end
end

function Spit:draw()
    if self.kind ~= "apple" then
        local c = self.shade or 1
        Draw.setColor(c, c, c, self.alpha)
        love.graphics.circle("fill", 0, 0, 4) -- (video F 432.6: small separate balls)
        Draw.setColor(1, 1, 1, 1)
    elseif self.glow and self.glow > 0 then
        love.graphics.setBlendMode("add")
        Draw.setColor(0.8, 1, 0.8, self.glow * 0.8)
        local tex = Assets.getTexture("bullets/green_orb")
        Draw.draw(tex, self.width / 2, self.height / 2, 0, 1.4, 1.4, tex:getWidth() / 2, tex:getHeight() / 2)
        love.graphics.setBlendMode("alpha")
        Draw.setColor(1, 1, 1, 1)
    end
    super.draw(self)
end

return Spit
