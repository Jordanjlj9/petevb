-- One of the "FRIEND INSIDE ME" letters (finale head section). They circle Pete's head on a
-- widening spiral, then fly straight out.
local Letter, super = Class(Bullet)

function Letter:init(cx, cy, letter, angle, spin)
    super.init(self, cx, cy, "finale/letters/" .. letter)
    self:setScale(2)
    self.cx, self.cy = cx, cy
    self.angle = angle
    self.spin = spin or 3
    self.r = 40
    self.t = 0
    self.damage = 16
    self.remove_offscreen = false
end

function Letter:update()
    self.t = self.t + DT
    if self.t < 1.0 then
        self.angle = self.angle + self.spin * DT
        self.r = 40 + 70 * self.t
        self.x = self.cx + math.cos(self.angle) * self.r
        self.y = self.cy + math.sin(self.angle) * self.r
    elseif not self.flying then
        self.flying = true
        self.physics.direction = self.angle + 0.4
        self.physics.speed = 7
    end
    super.update(self)
    if self.flying and (self.x < -40 or self.x > SCREEN_WIDTH + 40 or self.y < -40 or self.y > SCREEN_HEIGHT + 40) then
        self:remove()
    end
end

return Letter
