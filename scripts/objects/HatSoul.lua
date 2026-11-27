-- The green cowboy-hat SOUL from the finale's head section (part 4, 143.6-170): it sits at the
-- bottom of the screen (y 408) and only moves left and right (about 7 px a frame, x 100-540).
-- Green cartridges that land on it bounce back up.
---@class HatSoul : Soul
local HatSoul, super = Class(Soul)

function HatSoul:init(x, y)
    super.init(self, x, y, { 1, 1, 1 })
    self.sprite:setSprite("battle/soul_hat_green")
    self.sprite:setScale(1.5)
    self.lock_y = y
end

function HatSoul:doMovement()
    local dx = 0
    if Input.down("left") then dx = dx - 1 end
    if Input.down("right") then dx = dx + 1 end
    self.x = MathUtils.clamp(self.x + dx * 7 * DTMULT, 100, 540)
    self.y = self.lock_y
end

function HatSoul:greenBounce(bullet)
    Assets.playSound("bell", 0.8)
    bullet.reflected = true
    bullet.collidable = false
    bullet.physics.direction = -math.pi / 2
    bullet.physics.speed = 16
    bullet.rotation = -math.pi / 2
end

return HatSoul
