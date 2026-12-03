-- A flying cartridge with a green muzzle-flash star behind it ("Let's make some noise!").
-- Blocked by the shield SOUL.
local Cartridge, super = Class(Bullet)

function Cartridge:init(x, y, dir, speed, green)
    -- the sheet's star cartridges (white or green, two flickering frames); they point up-right
    super.init(self, x, y, green and "bullets/noise_cart_green" or "bullets/noise_cart_white")
    self.bullet_shaped = true -- [Z] can burst it right at the SOUL (ShieldSoul)
    self:setScale(2)
    self.sprite:play(0.08, true)
    self.rotation = dir + math.pi / 4
    self.physics.direction = dir
    self.physics.speed = speed
    self.green = green
    self.damage = 18
    self.remove_offscreen = false
    self.life = 0
    self.collider = CircleCollider(self, self.width / 2, self.height / 2, 9)
end

function Cartridge:update()
    self.life = self.life + DT
    local soul = Game.battle.soul
    if self.pushing then
        -- green one pushing through the shield toward the SOUL
        self.push_time = self.push_time + DT
        self.x = self.x + math.cos(self.push_dir) * 1.2 * DTMULT
        self.y = self.y + math.sin(self.push_dir) * 1.2 * DTMULT
    elseif not self.reflected and not self.dissolving and soul and soul.blocks then
        local d = MathUtils.dist(self.x, self.y, soul.x, soul.y)
        if d <= soul.radius + 8 and soul:blocks(self.x, self.y) then
            if self.green and soul.greenPush then
                soul:greenPush(self)
            else
                soul:catchBullet(self)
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


return Cartridge
