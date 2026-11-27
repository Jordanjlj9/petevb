-- The big green bullet that ends "Lock and loaded". It slams into the box from the right.
-- Facing the shield at it bounces it straight back; otherwise it hits the whole party.
local BigShot, super = Class(Bullet)

function BigShot:init(x, y)
    super.init(self, x, y, "bullets/green_bullet_1")
    self:setScale(2)
    self.physics.direction = math.pi
    self.physics.speed = 0
    self.damage = 22
    self.target = "ALL"
    self.collider = Hitbox(self, 7, 5, 61, 43)
    self.remove_offscreen = false
end

function BigShot:getTarget()
    return "ALL"
end

function BigShot:update()
    local soul = Game.battle.soul
    if not self.reflected and soul and soul.blocks then
        -- the shell's front edge (left side) reaches the shield
        local front = self.x - (self.width / 2 - 7) * self.scale_x
        if front - soul.x <= soul.radius + 4 and soul:blocks(soul.x + 100, soul.y) then
            soul:reflect(self)
            self.physics.speed = 12
            self.physics.direction = 0
            Game.battle:shakeCamera(3)
        end
    end
    super.update(self)
    if self.reflected and self.x > SCREEN_WIDTH + 140 then self:remove() end
end

return BigShot
