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

--- A green cartridge that touches the SOUL itself doesn't bounce back (full video 480.25): it
--- flashes white as it goes over the SOUL, the SOUL glows green with the bell, and it carries on
--- along its swoop, harmless, going grey and fading out.
function Cartridge:onCollide(soul)
    if self.green and not self.pushing and soul.greenBounce then
        if self.spent then return end
        self.spent = true
        self.collidable = false
        Assets.playSound("bell", 0.8)
        soul.pulse = 0.2
        self.sprite:setSprite("bullets/noise_cart_white")
        self.sprite:play(0.08, true)
        local shade = { 1 }
        Game.battle.timer:tween(0.15, shade, { 0.45 }, "linear")
        local spr = self.sprite
        Game.battle.timer:during(0.45, function()
            if not spr:isRemoved() then spr:setColor(shade[1], shade[1], shade[1]) end
        end)
        Game.battle.timer:after(0.15, function()
            if not self:isRemoved() then self:fadeOutAndRemove(0.3) end
        end)
    else
        super.onCollide(self, soul)
        if self.pushing then self:remove() end
    end
end


return Cartridge
