-- Where a crosshair shot lands: a brief flash that hurts if the SOUL is still there.
local Hole, super = Class(Bullet)

function Hole:init(x, y)
    super.init(self, x, y, "bullets/small_shot")
    self:setScale(2)
    self.collider = CircleCollider(self, self.width / 2, self.height / 2, 9)
    self.damage = 20
    self.t = 0
end

function Hole:update()
    self.t = self.t + DT
    if self.t > 0.12 then
        self.collider = nil
        self.alpha = math.max(0, 1 - (self.t - 0.12) * 4)
        if self.alpha <= 0 then self:remove() return end
    end
    super.update(self)
end

return Hole
