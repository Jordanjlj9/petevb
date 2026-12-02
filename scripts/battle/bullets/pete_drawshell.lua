-- The big green shell a cut-out cowboy fires in the quick-draw attack (part 3, 178.8-192.8).
-- It flies at the SOUL dark green and brightens as it gets close. Let it hit the SOUL: it bounces
-- straight back to the right and knocks the whole tower of cowboys over (the wave handles that).
-- If it misses, it just flies off the left side.
local DrawShell, super = Class(Bullet)

function DrawShell:init(x, y, dir, speed)
    super.init(self, x, y, "bullets/green_bullet_1")
    self:setScale(1.3)
    self:setOrigin(37 / 98, 26 / 51)
    self.collider = Hitbox(self, 9, 7, 57, 38)
    self.physics.direction = dir
    self.physics.speed = speed
    self.damage = 20
    self.destroy_on_hit = false
    self.remove_offscreen = false
    self.start_x = x
    self.bright = 0.35
    self:setColor(self.bright, self.bright, self.bright)
    -- the art's nose points left, which is where it flies first
    self.rotation = dir - math.pi
end

function DrawShell:update()
    if not self.reflected then
        -- dark green far away, full green once it's near the box
        local d = MathUtils.clamp((self.start_x - self.x) / 140, 0, 1)
        self.bright = 0.35 + 0.65 * d
        self:setColor(self.bright, self.bright, self.bright)
        -- and it grows as it comes (r3 178.9-179.15: ~86 px long -> ~130)
        local g = MathUtils.clamp((self.start_x - self.x) / 120, 0, 1)
        self:setScale(1.3 + 0.7 * g)
        if self.x < -120 then self:remove() return end
    end
    super.update(self)
end

function DrawShell:onCollide(soul)
    if self.reflected then return end
    self.reflected = true
    self.collidable = false
    self:setColor(1, 1, 1)
    if self.wave and self.wave.sfx then self.wave:sfx("bell", 0.8) else Assets.playSound("bell", 0.8) end
    -- a short stop on the SOUL, then straight back to the right
    self.physics.speed = 0
    self.rotation = 0
    self:setScale(2)
    self.scale_x = -2
    if soul.flashGreen then soul:flashGreen() end
    if self.wave and self.wave.onShellBounce then self.wave:onShellBounce(self) end
    -- (it's back on its way within a couple of frames, and fast: r3 179.15-179.45, ~600 px/s)
    Game.battle.timer:after(0.04, function()
        if not self:isRemoved() then
            self.physics.direction = 0
            self.physics.speed = 20
        end
    end)
end

--- Hits the cowboys: flashes pale, then bursts into bits.
function DrawShell:burst()
    self.physics.speed = 0
    self:setSprite("bullets/green_bullet_2")
    self:setColor(0.75, 0.75, 0.75)
    if self.wave and self.wave.sfx then self.wave:sfx("break2") else Assets.playSound("break2") end
    Game.battle.timer:after(0.07, function()
        if self:isRemoved() then return end
        -- a grey splat flecked with green (recording 179.6, 186.0, 192.8)
        self:setColor(0.8, 0.8, 0.8)
        self.sprite:setAnimation({ "bullets/green_bullet", 1 / 12, false, frames = { 3, 3, 4, 5, 6, 7 },
            callback = function() self:remove() end })
    end)
end

return DrawShell
