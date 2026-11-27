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
    if self.big then
        self.x = self.x + MathUtils.random(-1, 1)
    end
    super.update(self)
    if self.x < -80 then self:remove() end
end

return Letter
