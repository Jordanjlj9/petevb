-- Finale head section: something Pete's head spits up into the air that falls back down around
-- the SOUL like a fountain (gravity ~900 px/s²).
--  * the "FRIEND INSIDE ME" letters (r4 148.75-150.6): they pop out of his mouth one after
--    another, fly up over his head and drop down on both sides
--  * the little shells that shoot up out of the top of his head after he's been hit (154.25-156)
local Spell, super = Class(Bullet)

function Spell:init(x, y, tex, vx, vy, grav, spin)
    super.init(self, x, y, tex)
    self:setScale(2)
    self.vx, self.vy = vx or 0, vy or -500
    self.grav = grav or 900
    self.spin = spin or 0
    self.damage = 16
    self.remove_offscreen = false
end

function Spell:update()
    self.vy = self.vy + self.grav * DT
    self.x = self.x + self.vx * DT
    self.y = self.y + self.vy * DT
    if self.spin ~= 0 then self.rotation = self.rotation + self.spin * DT end
    super.update(self)
    if self.y > SCREEN_HEIGHT + 50 or self.x < -80 or self.x > SCREEN_WIDTH + 80 then self:remove() end
end

return Spell
