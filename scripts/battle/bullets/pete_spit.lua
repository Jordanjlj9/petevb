-- A white pellet or green orb that flies at the SOUL in a straight line and can be blocked by the shield.
local Spit, super = Class(Bullet)

---@param kind string "pellet" or "orb"
function Spit:init(x, y, dir, speed, kind)
    if kind == "orb" then
        super.init(self, x, y, "bullets/green_orb")
        self:setScale(2)
        self.damage = 22
    else
        super.init(self, x, y)
        self.width, self.height = 12, 12
        self.collider = CircleCollider(self, 0, 0, 5)
        self.damage = 16
    end
    self.kind = kind
    self.physics.direction = dir
    self.physics.speed = speed
    self.remove_offscreen = false
    self.life = 0
end

function Spit:update()
    self.life = self.life + DT
    local soul = Game.battle.soul
    if soul and soul.blocks then
        local d = MathUtils.dist(self.x, self.y, soul.x, soul.y)
        if d <= soul.radius + 8 and soul:blocks(self.x, self.y) then
            soul:onBlock()
            self:remove()
            return
        end
    end
    super.update(self)
    if self.life > 6 then self:remove() end
end

function Spit:draw()
    if self.kind ~= "orb" then
        Draw.setColor(1, 1, 1, 1)
        love.graphics.circle("fill", 0, 0, 6)
    end
    super.draw(self)
end

return Spit
