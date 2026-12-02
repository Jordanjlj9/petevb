-- The giant marionette horse from "Onwards my steed!", built from the official sheet's puppet
-- parts (2x): X-eyed head, stitched body, a jaw that drops open when it spits, jointed legs (two
-- pinned planks and a black hoof each), a waving tail, and the green strings it hangs from.
-- `damage` 1-3 swaps the head and body for the frayed and torn versions.
---@class PuppetHorse : Object
local PuppetHorse, super = Class(Object)

local LEG_L = 40          -- length of one leg plank (2x)
-- leg planks: the pin is at sprite (18, 4) and the plank runs down-left at 135 degrees
local PIN_X, PIN_Y, PLANK_ANGLE = 18, 4, 3 * math.pi / 4
-- hips (body centre = 0, 0), far pair first
local HIPS = {
    { x = -24, y = 22, front = true, far = true, off = 0.7 },
    { x = 44, y = 22, front = false, far = true, off = 0.7 },
    { x = -40, y = 24, front = true, far = false, off = 0 },
    { x = 30, y = 24, front = false, far = false, off = 0 },
}
-- where the strings are tied (body space) and how far their top end leans
local STRINGS = { { -78, -70, 14 }, { -38, -22, 30 }, { 36, -24, 52 }, { 52, 20, 70 }, { -44, 48, -8 } }

function PuppetHorse:init(x, y)
    super.init(self, x, y)
    self.layer = BATTLE_LAYERS["above_arena"]
    self.t = 0
    self.damage = 1
    self.tilt = 0
    self.jaw = 0          -- 0 closed .. 1 open
    self.jaw_target = 0
    self.gallop = 0
    self.last_y = y
    self.flash = 0
end

function PuppetHorse:setMouth(open)
    self.jaw_target = open and 1 or 0
end

function PuppetHorse:hurt()
    self.damage = math.min(3, self.damage + 1)
    self.flash = 0.25
end

--- Where its mouth is (for spitting), in battle coordinates.
function PuppetHorse:getMouth()
    -- just inside the open jaw: between the upper lip and the jaw's tip (the jaw hangs from a pin at
    -- (-46, -18) and its tip swings down to about (-90, 9) when it's open)
    local mx, my = self:bodyToWorld(-88, -6 + 12 * self.jaw)
    return mx, my
end

function PuppetHorse:bodyToWorld(bx, by)
    local c, s = math.cos(self.tilt), math.sin(self.tilt)
    return self.x + bx * c - by * s, self.y + bx * s + by * c
end

function PuppetHorse:update()
    super.update(self)
    self.t = self.t + DT
    -- lean with the bounce: nose up while rising, down while dropping
    local vy = (self.y - self.last_y) / math.max(DT, 1 / 60)
    self.last_y = self.y
    self.tilt = MathUtils.approach(self.tilt, MathUtils.clamp(vy / 900, -0.22, 0.22), 0.6 * DT)
    self.gallop = self.gallop + DT * 5.5
    self.jaw = MathUtils.approach(self.jaw, self.jaw_target, DT * 8)
    if self.flash > 0 then self.flash = self.flash - DT end
end

local function drawPart(path, x, y, r, ox, oy, sx)
    local tex = Assets.getTexture(path)
    if tex then Draw.draw(tex, x, y, r or 0, (sx or 1) * 2, 2, ox or tex:getWidth() / 2, oy or tex:getHeight() / 2) end
end

function PuppetHorse:drawLeg(hip)
    local ph = self.gallop + (hip.front and 0 or math.pi) + hip.off
    local a1 = math.pi / 2 + (hip.front and -0.15 or 0.15) + math.sin(ph) * 0.55
    local a2 = a1 + (hip.front and 0.55 or -0.45) + math.sin(ph + 1.2) * 0.45
    local kx, ky = hip.x + math.cos(a1) * LEG_L, hip.y + math.sin(a1) * LEG_L
    local fx, fy = kx + math.cos(a2) * LEG_L, ky + math.sin(a2) * LEG_L
    drawPart("bullets/mhorse_leg", hip.x, hip.y, a1 - PLANK_ANGLE, PIN_X, PIN_Y)
    drawPart("bullets/mhorse_leg", kx, ky, a2 - PLANK_ANGLE, PIN_X, PIN_Y)
    drawPart("bullets/mhorse_hoof", fx, fy + 2, math.sin(ph) * 0.3, 10, 3)
end

function PuppetHorse:draw()
    local d = self.damage
    -- strings first (they're behind everything), in screen space from the top of the screen
    love.graphics.push()
    love.graphics.origin()
    love.graphics.setLineWidth(2)
    Draw.setColor(0.1, 0.75, 0.15, 1)
    for _, st in ipairs(STRINGS) do
        local wx, wy = self:bodyToWorld(st[1], st[2])
        love.graphics.line(wx, wy, self.x + st[1] + st[3], -10)
    end
    love.graphics.setLineWidth(1)
    love.graphics.pop()

    Draw.setColor(1, 1, 1, 1)
    love.graphics.push()
    love.graphics.rotate(self.tilt)
    -- far legs, tail, body, near legs, jaw, head
    for _, hip in ipairs(HIPS) do if hip.far then self:drawLeg(hip) end end
    local tf = 1 + math.floor(self.t * 10) % 7
    drawPart("bullets/mhorse_tail_" .. tf, 50, -28, 0, 2, 22)
    drawPart("bullets/mhorse_body_" .. d, 0, 0, 0, 30, d == 3 and 22 or 16)
    for _, hip in ipairs(HIPS) do if not hip.far then self:drawLeg(hip) end end
    -- the jaw hangs from a pin at the back of the cheek and swings down when it spits
    drawPart("bullets/mhorse_jaw_" .. (d >= 2 and 2 or 1), -46, -18, -0.55 * self.jaw, 26, 3)
    drawPart("bullets/mhorse_head_" .. d, -72, -40, 0)
    love.graphics.pop()
    if self.flash > 0 then
        -- brief white flash when a bounced orb hits it
        love.graphics.setBlendMode("add")
        Draw.setColor(1, 1, 1, self.flash * 2)
        love.graphics.push()
        love.graphics.rotate(self.tilt)
        drawPart("bullets/mhorse_body_" .. d, 0, 0, 0, 30, 16)
        drawPart("bullets/mhorse_head_" .. d, -72, -40, 0)
        love.graphics.pop()
        love.graphics.setBlendMode("alpha")
    end
    Draw.setColor(1, 1, 1, 1)
    super.draw(self)
end

return PuppetHorse
