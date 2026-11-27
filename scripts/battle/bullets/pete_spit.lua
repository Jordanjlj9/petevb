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
    if self.pushing then
        -- green orb pushing through the shield toward the SOUL
        self.push_time = self.push_time + DT
        self.x = self.x + math.cos(self.push_dir) * 1.2 * DTMULT
        self.y = self.y + math.sin(self.push_dir) * 1.2 * DTMULT
    elseif not self.reflected and soul and soul.blocks then
        local d = MathUtils.dist(self.x, self.y, soul.x, soul.y)
        if d <= soul.radius + 8 and soul:blocks(self.x, self.y) then
            if self.kind == "orb" then
                soul:greenPush(self)
            else
                soul:onBlock()
                self:remove()
                return
            end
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


function Spit:onCollide(soul)
    if self.kind == "orb" and not self.pushing and soul.greenBounce then
        soul:greenBounce(self)
    else
        super.onCollide(self, soul)
        if self.pushing then self:remove() end
    end
end

return Spit
