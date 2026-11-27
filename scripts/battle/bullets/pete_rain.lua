-- Finale head section: a cartridge with a starburst muzzle. It shoots up out of the head, leaves
-- the top of the screen and comes straight back down at `drop_x`. White ones hurt. The green one
-- bounces off the SOUL and flies back up into Pete's face (that's how you hurt him).
local Rain, super = Class(Bullet)

function Rain:init(x, y, dir, drop_x, green)
    super.init(self, x, y, green and "bullets/cart_1" or "bullets/cart_3")
    self:setScale(1.5)
    self.green = green
    self.drop_x = drop_x
    self.physics.direction = dir
    self.physics.speed = 13
    self.rotation = dir + math.pi / 2
    self.damage = 18
    self.remove_offscreen = false
    self.falling = false
end

function Rain:update()
    super.update(self)
    if not self.falling and not self.reflected and self.y < -60 then
        self.falling = true
        self.x = self.drop_x
        self.y = -50
        self.physics.direction = math.pi / 2
        self.physics.speed = 14
        self.rotation = math.pi
    end
    if self.reflected then
        local wave = self.wave
        if wave and wave.head and self.y < 300 and math.abs(self.x - 320) < 120 then
            wave:headHit(self)
            self:remove()
            return
        end
        if self.y < -80 then self:remove() end
    elseif self.falling and self.y > SCREEN_HEIGHT + 60 then
        self:remove()
    end
end

function Rain:onCollide(soul)
    if self.green and soul.greenBounce and not self.reflected then
        soul:greenBounce(self)
    elseif not self.green then
        super.onCollide(self, soul)
    end
end

return Rain
