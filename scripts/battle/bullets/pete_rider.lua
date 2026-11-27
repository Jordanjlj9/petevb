-- Little white cowboy riders galloping across the screen.
local Rider, super = Class(Bullet)

function Rider:init(x, y, speed, horse_only)
    super.init(self, x, y, horse_only and "bullets/horse" or "bullets/rider")
    self:setScale(2)
    self.sprite:play(0.06, true)
    self.physics.speed_x = speed
    if speed > 0 then self.scale_x = -2 end
    self.collider = Hitbox(self, 10, 16, 24, 30)
    self.damage = 17
    self.remove_offscreen = false
end

function Rider:update()
    super.update(self)
    if self.x < -120 or self.x > SCREEN_WIDTH + 120 then
        self:remove()
    end
end

return Rider
