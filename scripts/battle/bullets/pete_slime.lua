-- Finale head section: the green goo (sheet cells 694-696) that splats onto Pete's face after
-- the dynamite lands (r4 152.25 / 158.9 / 164.75). It creeps up over his eyes, slides along his
-- face and drips off. Catch it on the SOUL and it's launched straight back into his face — that's
-- how you hit him (SLAM! POW! KA-BLAM!). It never hurts you; if you miss it, it falls away.
local Slime, super = Class(Bullet)

function Slime:init(x, y, slide_x, drift, wave)
    super.init(self, x, y, "finale/blob")
    self.sprite:play(0.1, true)
    self:setScale(0.8)
    self.wave = wave
    self.x0, self.y0 = x, y
    self.slide_x = slide_x
    self.drift = drift or 0
    self.state = "face"
    self.is_slime = true
    self.t = 0
    self.damage = 0
    self.collidable = false
    self.remove_offscreen = false
    self.collider = CircleCollider(self, 18, 15, 13)
    self.layer = BATTLE_LAYERS["above_bullets"]
end

local function lerp(a, b, k) return a + (b - a) * k end

function Slime:update()
    self.t = self.t + DT
    local t = self.t
    if self.state == "face" then
        if t < 0.3 then
            -- splats on round his mouth and creeps up over his eyes (152.25-152.55)
            local k = 1 - (1 - t / 0.3) ^ 2
            self.x = lerp(self.x0, self.x0 + 6, k)
            self.y = lerp(self.y0, 150, k)
            self:setScale(lerp(0.8, 2, k))
        elseif t < 0.65 then
            -- slides along his face (152.55-152.9)
            local k = (t - 0.3) / 0.35
            k = k * k * (3 - 2 * k)
            self.x = lerp(self.x0 + 6, self.slide_x, k)
            self.y = lerp(150, 170, k)
            self:setScale(2)
        else
            -- and drips off (152.9-153.2)
            self.state = "fall"
            self.vx = self.drift
            self.vy = 250
            self.collidable = true
        end
    elseif self.state == "fall" then
        self.vy = self.vy + 2500 * DT
        self.x = self.x + self.vx * DT
        self.y = self.y + self.vy * DT
        self.vx = self.vx * (1 - 2.5 * DT)
        if self.y > SCREEN_HEIGHT + 50 then
            self:remove()
            if self.wave then self.wave:slimeDone(false) end
        end
    elseif self.state == "caught" then
        -- squashes onto the SOUL (153.23-153.3)...
        local k = math.min(1, t / 0.08)
        self:setScale(lerp(2, 2.7, k))
        self:setColor(lerp(1, 0.75, k), 1, lerp(1, 0.75, k))
        if t >= 0.1 then
            self.state = "launch"
            self.t = 0
            self.lx, self.ly = self.x, self.y
            self:setColor(1, 1, 1)
        end
    elseif self.state == "launch" then
        -- ...and is flung straight back up into his face (153.3-153.67)
        local k = math.min(1, t / 0.37)
        local e = 1 - (1 - k) ^ 2
        local hx, hy = 320, 168
        self.x = lerp(self.lx, hx, e)
        self.y = lerp(self.ly, hy, e)
        self:setScale(lerp(2.7, 2, k))
        if k >= 1 then
            self:remove()
            if self.wave then self.wave:slimeDone(true) end
            return
        end
    end
    super.update(self)
end

function Slime:onCollide(soul)
    if self.state ~= "fall" then return end
    self.state = "caught"
    self.t = 0
    self.collidable = false
    self.x = (self.x + soul.x) / 2
    Assets.playSound("bell", 0.9)
    Assets.playSound("bump", 0.8)
end

return Slime
