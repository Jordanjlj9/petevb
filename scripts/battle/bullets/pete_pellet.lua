-- Small white pellet (boot attacks). Moves with simple physics. kind "star" draws the little
-- white star (bullets/spur_star) instead of a dot.
local Pellet, super = Class(Bullet)

function Pellet:init(x, y, sx, sy, gravity, kind)
    super.init(self, x, y)
    self.width, self.height = 10, 10
    self.collider = CircleCollider(self, 0, 0, 4)
    self.physics.speed_x = sx or 0
    self.physics.speed_y = sy or 0
    self.physics.gravity = gravity or 0
    self.damage = 16
    self.kind = kind
    if kind == "star" then
        self.star = Sprite("bullets/spur_star", 0, 0)
        self.star:setOrigin(0.5, 0.5)
        self:addChild(self.star)
    end
end

function Pellet:update()
    if self.size and not self.sized then
        self.sized = true
        self.collider = CircleCollider(self, 0, 0, 4 * self.size)
    end
    super.update(self)
    if self.star then
        self.star.rotation = self.star.rotation + 0.2 * DTMULT
        if self.grey then self.star:setColor(0.55, 0.55, 0.55) else self.star:setColor(1, 1, 1) end
    end
end

function Pellet:draw()
    if not self.star then
        if self.grey then Draw.setColor(0.55, 0.55, 0.55, 1) else Draw.setColor(1, 1, 1, 1) end
        love.graphics.circle("fill", 0, 0, 5 * (self.size or 1))
    end
    super.draw(self)
end

return Pellet
