-- The big green shell that ends "Lock and loaded". It slams into the box from the right.
-- Green bullets can't be stopped by the shield: against it the shell slows down, the shield goes
-- grey and the shell pushes through and hits the whole party. If it reaches the SOUL with the
-- shield turned away, it bounces back off the SOUL instead.
local BigShot, super = Class(Bullet)

function BigShot:init(x, y)
    super.init(self, x, y, "bullets/green_bullet_1")
    self.bullet_shaped = true -- [Z] can burst it right at the SOUL (ShieldSoul)
    self:setScale(2)
    self.physics.direction = math.pi
    self.physics.speed = 0
    self.damage = 22
    self.is_green = true
    self.target = "ALL"
    self.collider = Hitbox(self, 7, 5, 61, 43)
    self.remove_offscreen = false
end

function BigShot:getTarget()
    return "ALL"
end

function BigShot:update()
    local soul = Game.battle.soul
    if self.pushing then
        -- through the shield to the SOUL in ~1.4 s (video)
        self.push_time = self.push_time + DT
        self.x = self.x + math.cos(self.push_dir) * 1.3 * DTMULT
        self.y = self.y + math.sin(self.push_dir) * 1.3 * DTMULT
    elseif not self.reflected and soul and soul.blocks then
        -- the shell's front edge reaches the shield
        local front = MathUtils.dist(self.x, self.y, soul.x, soul.y) - (self.width / 2 - 7) * self.scale_x
        if front <= soul.radius + 4 and soul:blocks(self.x, self.y) then
            soul:greenPush(self)
            Game.battle:shakeCamera(2)
        end
    end
    super.update(self)
    if self.reflected and self.x > SCREEN_WIDTH + 140 then self:remove() end
end

function BigShot:onCollide(soul)
    if self.pushing then
        -- pushed through the shield: hits everyone, then fades
        super.onCollide(self, soul)
        self.collidable = false
        self:fadeOutAndRemove(0.1)
    elseif soul.greenBounce then
        soul:greenBounce(self)
        self.physics.speed = 12
    else
        super.onCollide(self, soul)
    end
end

--- [Z] right at the SOUL: pale flash, then it bursts into bits (frames from the ambush).
function BigShot:shatter()
    self:setSprite("bullets/green_bullet_2")
    Game.battle.timer:after(1 / 30, function()
        if self:isRemoved() then return end
        self.sprite:setAnimation({ "bullets/green_bullet", 1 / 20, false, frames = { 3, 4, 5, 6, 7 },
            callback = function() self:remove() end })
    end)
end

return BigShot
