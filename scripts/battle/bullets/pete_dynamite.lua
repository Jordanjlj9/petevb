-- Finale head section: the star cartridges ("dynamite", sheet cells 492-495). Five of them pop up
-- out of the top of Pete's head and fly up into a row along the top of the screen (r4 150.56-
-- 151.15), then they just fall: straight down, star first, onto the SOUL's row (~152.1, like the
-- recording) and on off the bottom.
-- White ones hurt. A green one just bounces off the SOUL and goes spinning away (152.0-152.3).
local Dynamite, super = Class(Bullet)

-- where each of the five ends up across the top (their x as they fall)
local SLOTS = { 48, 236, 320, 404, 592 }
local START_X, START_Y = 330, 150
local TOP_Y = { 46, 30, 22, 30, 46 }
local RISE = 0.6         -- out of his head and up to the top
local HANG = 0.06        -- a moment at the top as they flip round
local GRAVITY = 900      -- px/s^2 once they drop
-- seconds from launch to the SOUL's row (y 408), for the wave's timing
Dynamite.LAND_TIME = RISE + HANG + math.sqrt(2 * (408 - TOP_Y[1]) / GRAVITY)

function Dynamite:init(slot, green)
    super.init(self, START_X, START_Y, green and "bullets/cart_1" or "bullets/cart_3")
    self.sprite:setAnimation({ "bullets/cart", 0.08, true, frames = green and { 1, 2 } or { 3, 4 } })
    self:setScale(2)
    self.slot = slot
    self.green = green
    self.t = 0
    self.damage = 18
    self.remove_offscreen = false
    self.collidable = false
    self.tx, self.ty = SLOTS[slot], TOP_Y[slot]
    -- the green one (the one you send back at him) always goes to the same place: over on the
    -- left, coming down on the bottom left where it goes off (full video 711.6), never a
    -- different side each time
    if green then self.tx, self.ty = 150, 30 end
    -- the star points the way it's going: up and out of his head first...
    self.up_angle = math.atan2(self.ty - START_Y, self.tx - START_X)
    self.collider = CircleCollider(self, self.width / 2, self.height / 2, 8)
    self.vy = 0
    self:setStar(self.up_angle)
end

--- The sprite's star points up-right, so the rotation is the star's direction + 45 degrees.
function Dynamite:setStar(angle)
    self.rotation = angle + math.pi / 4
end

function Dynamite:update()
    self.t = self.t + DT
    local t = self.t
    if self.bounced then
        -- knocked away off the SOUL: up and away, turning slowly
        self.vy = self.vy + 2800 * DT
        self.x = self.x + self.vx * DT
        self.y = self.y + self.vy * DT
        self.rotation = self.rotation + self.turn * DT
    elseif t <= RISE then
        local k = t / RISE
        k = 1 - (1 - k) * (1 - k)
        self.x = START_X + (self.tx - START_X) * k
        self.y = START_Y + (self.ty - START_Y) * k
        if t > 0.12 then self.collidable = true end
    elseif t <= RISE + HANG then
        -- flips round to point straight down
        self.x, self.y = self.tx, self.ty
        local k = (t - RISE) / HANG
        self:setStar(self.up_angle + MathUtils.angleDiff(math.pi / 2, self.up_angle) * k)
    else
        -- and drops
        self.x = self.tx
        self.vy = self.vy + GRAVITY * DT
        self.y = self.y + self.vy * DT
        self:setStar(math.pi / 2)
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
        if soul then soul.pulse = 0.2 end
        return
    end
    super.onCollide(self, soul)
end

return Dynamite
