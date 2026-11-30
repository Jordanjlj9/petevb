-- Little white cowboy riders galloping across the screen.
local Rider, super = Class(Bullet)

-- horse_only: just the horse (frames 3-8 of bullets/horse); hat: a cowboy in a hat riding it
-- (frames 1-2, the ones that fill the screen in turn 3); otherwise the lasso rider (bullets/rider)
function Rider:init(x, y, speed, horse_only, hat)
    super.init(self, x, y, (horse_only or hat) and "bullets/horse_1" or "bullets/rider")
    self:setScale(2)
    if hat then
        self.sprite:setAnimation({ "bullets/horse", 0.12, true, frames = { 1, 2 } })
    elseif horse_only then
        self.sprite:setAnimation({ "bullets/horse", 0.06, true })
    else
        self.sprite:play(0.06, true)
    end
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
