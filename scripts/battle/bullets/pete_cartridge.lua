-- A flying cartridge with a green muzzle-flash star behind it ("Let's make some noise!").
-- Blocked by the shield SOUL.
local Cartridge, super = Class(Bullet)

function Cartridge:init(x, y, dir, speed, green)
    super.init(self, x, y, "battle/shell_8")
    self:setScale(2)
    -- shell_8 points up-right; turn it to point where it flies
    self.rotation = dir + math.pi / 4
    self.physics.direction = dir
    self.physics.speed = speed
    self.green = green
    if green then self:setColor(0.4, 1, 0.4) end
    self.damage = 18
    self.remove_offscreen = false
    self.life = 0
    self.collider = CircleCollider(self, self.width / 2, self.height / 2, 7)
end

function Cartridge:update()
    self.life = self.life + DT
    local soul = Game.battle.soul
    if self.pushing then
        -- green one pushing through the shield toward the SOUL
        self.push_time = self.push_time + DT
        self.x = self.x + math.cos(self.push_dir) * 1.2 * DTMULT
        self.y = self.y + math.sin(self.push_dir) * 1.2 * DTMULT
    elseif not self.reflected and soul and soul.blocks then
        local d = MathUtils.dist(self.x, self.y, soul.x, soul.y)
        if d <= soul.radius + 8 and soul:blocks(self.x, self.y) then
            if self.green and soul.greenPush then
                soul:greenPush(self)
            else
                soul:onBlock()
                self:remove()
                return
            end
        end
    end
    super.update(self)
    if self.reflected then self.rotation = self.physics.direction + math.pi / 4 end
    if self.life > 5 then self:remove() end
end

--- Green cartridges bounce back off the SOUL itself (r3 130.0, 131.8, 134.4, 136.0).
function Cartridge:onCollide(soul)
    if self.green and not self.pushing and soul.greenBounce then
        soul:greenBounce(self)
    else
        super.onCollide(self, soul)
        if self.pushing then self:remove() end
    end
end

function Cartridge:draw()
    -- green star burst at the back end
    local r = 10 + math.sin(self.life * 40) * 2
    Draw.setColor(0.2, 1, 0.3, 0.9)
    local pts = {}
    for i = 0, 9 do
        local a = i / 10 * math.pi * 2
        local rr = (i % 2 == 0) and r or r * 0.45
        table.insert(pts, 4 + math.cos(a) * rr)
        table.insert(pts, 22 + math.sin(a) * rr)
    end
    love.graphics.polygon("fill", pts)
    Draw.setColor(1, 1, 1, 1)
    super.draw(self)
end

return Cartridge
