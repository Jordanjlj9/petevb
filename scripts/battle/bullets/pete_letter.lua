-- A hollered letter (Y / E / HAW!) flying left with a little wobble.
local Letter, super = Class(Bullet)

function Letter:init(x, y, tex, speed)
    super.init(self, x, y, "bullets/" .. tex)
    self:setScale(2)
    self.physics.speed_x = -speed
    self.wobble = MathUtils.random(0, math.pi * 2)
    self.base_y = y
    self.damage = 16
    self.remove_offscreen = false
    if tex == "haw" then
        self.damage = 22
        self.collider = Hitbox(self, 6, 6, 40, 42)
    end
end

function Letter:update()
    self.wobble = self.wobble + 0.25 * DTMULT
    self.y = self.base_y + math.sin(self.wobble) * 3
    -- a bounced green HAW! flies back into VB's face
    if self.reflected and self.wave and self.wave.head then
        local h = self.wave.head
        if self.x >= h.x - 24 then
            self.wave:headHit()
            self:remove()
            return
        end
    end
    if self.big then
        self.x = self.x + MathUtils.random(-1, 1)
    end
    -- hollered letters speed up as they go
    if self.accel and not self.reflected then
        self.physics.speed_x = math.max(-14, self.physics.speed_x - self.accel * DTMULT)
    end
    super.update(self)
    if self.x < -80 then self:remove() end
end

--- Green HAW!: touching the SOUL bounces it straight back (no damage).
function Letter:onCollide(soul)
    if self.green and not self.reflected then
        self.reflected = true
        self.collidable = false
        self.physics.speed_x = 18
        Assets.playSound("bell", 0.8)
        if soul.pulse ~= nil or soul.greenBounce then soul.pulse = 0.2 end
        -- (the moment you send it back you can't also be caught by an E right next to you)
        for _, b in ipairs(Game.stage:getObjects(Bullet)) do
            if b ~= self and not b.green and b.collidable ~= false
                and MathUtils.dist(b.x, b.y, soul.x, soul.y) < 70 then
                b.collidable = false
                b:fadeOutAndRemove(0.15)
            end
        end
        return
    end
    super.onCollide(self, soul)
end

return Letter
