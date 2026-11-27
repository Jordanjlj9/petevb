-- A gold cartridge that circles the box (on an ellipse around the SOUL) and then dives in
-- sideways, straight at the SOUL (finale stage + "Ready. Aim. FIRE!", r4 70.0-70.6 / 127.5-128.5).
-- Stopped by the shield like the other shots.
local Orbit, super = Class(Bullet)

---@param a0 number  start angle on the ellipse (radians, 0 = right of the SOUL)
---@param a1 number  angle where it leaves the ellipse and dives in (0 = from the right, pi = from the left)
---@param spin number angular speed in radians per second (sign = direction)
function Orbit:init(cx, cy, a0, a1, spin, rx, ry)
    self.rx, self.ry = rx or 200, ry or 160
    super.init(self, cx + math.cos(a0) * self.rx, cy + math.sin(a0) * self.ry, "bullets/pete_bullet_yellow")
    self:setScale(2)
    self.cx, self.cy = cx, cy
    self.a = a0
    self.a1 = a1
    self.spin = spin
    self.diving = false
    self.damage = 18
    self.remove_offscreen = false
end

function Orbit:update()
    local soul = Game.battle.soul
    if not self.diving then
        local prev = self.a
        self.a = self.a + self.spin * DT
        local x, y = self.cx + math.cos(self.a) * self.rx, self.cy + math.sin(self.a) * self.ry
        self.rotation = math.atan2(y - self.y, x - self.x) + math.pi -- round tip (left in the art) leads
        self.x, self.y = x, y
        -- crossed the dive angle?
        local d0 = MathUtils.angleDiff(self.a1, prev)
        local d1 = MathUtils.angleDiff(self.a1, self.a)
        if (d0 > 0) ~= (d1 > 0) and math.abs(d1) < 1 then
            self.diving = true
            local dir = math.atan2(self.cy - self.y, self.cx - self.x)
            self.physics.direction = dir
            self.physics.speed = 9
            self.rotation = dir + math.pi
        end
    elseif soul and soul.blocks then
        local d = MathUtils.dist(self.x, self.y, soul.x, soul.y)
        if d <= soul.radius + 6 and soul:blocks(self.x, self.y) then
            soul:onBlock()
            self:remove()
            return
        end
    end
    super.update(self)
    if self.diving and (self.x < -60 or self.x > SCREEN_WIDTH + 60) then self:remove() end
end

return Orbit
