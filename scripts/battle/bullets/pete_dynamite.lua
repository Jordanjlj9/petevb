-- Finale head section: a lit stick of dynamite (sheet cells 492-495). Five of them shoot up out of
-- the top of Pete's head, bunch up in a row over it, spread out along the top of the screen and
-- tumble end over end down onto the SOUL's row (traced from r4 150.5-152.2 and 157.2-158.8).
-- White ones hurt. A green one just bounces off the SOUL and goes spinning away.
local Dynamite, super = Class(Bullet)

-- seconds after launch -> x of each of the five sticks / y (shared) / where the fuse points
local XT = { 0, 0.3, 0.5, 0.9, 1.1, 1.57 }
local XS = {
    { 330, 236, 190, 148, 120, 38 },
    { 330, 290, 300, 308, 300, 248 },
    { 330, 341, 330, 348, 350, 318 },
    { 330, 390, 380, 398, 396, 402 },
    { 330, 446, 480, 508, 540, 588 },
}
local YT = { 0, 0.3, 0.5, 0.7, 0.9, 1.1, 1.3, 1.4, 1.5, 1.57 }
local YS = { 150, 76, 40, 50, 88, 120, 210, 260, 340, 400 }
local AT = { 0, 0.3, 0.5, 1.0, 1.45, 1.6 }
local AS = { -math.pi / 4, 0, math.pi / 2, math.pi, 3 * math.pi / 2, 3 * math.pi / 2 + 0.4 }
Dynamite.LAND_TIME = 1.57

local function sample(ts, vs, t)
    if t <= ts[1] then return vs[1] end
    for i = 1, #ts - 1 do
        if t <= ts[i + 1] then
            return vs[i] + (vs[i + 1] - vs[i]) * (t - ts[i]) / (ts[i + 1] - ts[i])
        end
    end
    return vs[#vs]
end

function Dynamite:init(slot, green)
    super.init(self, 330, 150, green and "bullets/cart_1" or "bullets/cart_3")
    self.sprite:setAnimation({ green and "bullets/cart" or "bullets/cart", 0.08, true, frames = green and { 1, 2 } or { 3, 4 } })
    self:setScale(2)
    self.slot = slot
    self.green = green
    self.t = 0
    self.damage = 18
    self.remove_offscreen = false
    self.collidable = false
    -- the stick's body (the sprite is drawn diagonally, fuse at the top right)
    self.collider = CircleCollider(self, 17, 30, 7)
    self:place()
end

--- The sprite's fuse points up-right, so the rotation is the fuse direction + 45 degrees.
function Dynamite:place()
    local t = self.t
    if t <= Dynamite.LAND_TIME then
        self.x = sample(XT, XS[self.slot], t)
        self.y = sample(YT, YS, t)
    end
    self.rotation = sample(AT, AS, t) + math.pi / 4
end

function Dynamite:update()
    self.t = self.t + DT
    if self.bounced then
        -- knocked away off the SOUL (r4 152.07-152.6): up and away, turning slowly
        self.vy = self.vy + 2800 * DT
        self.x = self.x + self.vx * DT
        self.y = self.y + self.vy * DT
        self.rotation = self.rotation + self.turn * DT
    elseif self.t <= Dynamite.LAND_TIME then
        self:place()
        -- out of his head now: watch out
        if self.t > 0.3 then self.collidable = true end
    else
        -- keeps falling off the bottom of the screen
        self.vy = (self.vy or 900) + 1500 * DT
        self.y = self.y + self.vy * DT
        self.rotation = sample(AT, AS, self.t) + math.pi / 4
    end
    super.update(self)
    if self.y > SCREEN_HEIGHT + 60 or self.x < -80 or self.x > SCREEN_WIDTH + 80 then self:remove() end
end

function Dynamite:onCollide(soul)
    if self.green then
        if self.bounced then return end
        self.bounced = true
        self.collidable = false
        local dir = (soul.x < 170) and 1 or -1
        self.vx = 560 * dir
        self.vy = -800
        self.turn = -2.5 * dir
        Assets.playSound("bell", 0.8)
        return
    end
    super.onCollide(self, soul)
end

return Dynamite
