-- Small white pellet (used by the boot attack). Moves with simple physics.
local Pellet, super = Class(Bullet)

function Pellet:init(x, y, sx, sy, gravity)
    super.init(self, x, y)
    self.width, self.height = 10, 10
    self.collider = CircleCollider(self, 0, 0, 4)
    self.physics.speed_x = sx or 0
    self.physics.speed_y = sy or 0
    self.physics.gravity = gravity or 0
    self.damage = 16
end

function Pellet:draw()
    Draw.setColor(1, 1, 1, 1)
    love.graphics.circle("fill", 0, 0, 5)
    super.draw(self)
end

return Pellet
