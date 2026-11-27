-- The big green bullet that ends "Lock and loaded". It slams into the box from the right
-- and hits the whole party unless the shield faces it.
local BigShot, super = Class(Bullet)

function BigShot:init(x, y)
    super.init(self, x, y, "bullets/green_bullet_1")
    self:setScale(2)
    self.physics.direction = math.pi
    self.physics.speed = 0
    self.damage = 22
    self.target = "ALL"
    self.blocked = false
    self.collider = Hitbox(self, 4, 8, 40, 36)
end

function BigShot:getTarget()
    return "ALL"
end

function BigShot:update()
    local soul = Game.battle.soul
    if not self.blocked and soul and soul.blocks then
        local d = MathUtils.dist(self.x, self.y, soul.x, soul.y)
        if d <= soul.radius + 50 and soul:blocks(self.x, self.y) then
            self.blocked = true
            soul:onBlock()
            self.physics.speed = 0
            self.collider = nil
            self.sprite:setSprite("bullets/green_bullet")
            self.sprite:play(0.07, false, function() self:remove() end)
        end
    end
    super.update(self)
end

return BigShot
