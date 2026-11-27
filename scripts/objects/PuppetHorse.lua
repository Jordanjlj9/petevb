-- The giant marionette horse from "Onwards my steed!".
-- Its head is the X-eyed horse head from the official sheet; the jointed body, legs, tail and
-- green strings are drawn in code (the sheet doesn't include the body).
---@class PuppetHorse : Object
local PuppetHorse, super = Class(Object)

function PuppetHorse:init(x, y)
    super.init(self, x, y)
    self.layer = BATTLE_LAYERS["above_arena"]
    self.t = 0
    self.mouth_open = false
    self.head = Sprite("bullets/horse_head", -70, -78)
    self.head:setOrigin(0.5, 0.5)
    self.head:setScale(2)
    self:addChild(self.head)
end

function PuppetHorse:setMouth(open)
    self.mouth_open = open
    self.head:setSprite(open and "bullets/horse_part_c" or "bullets/horse_head")
end

function PuppetHorse:update()
    super.update(self)
    self.t = self.t + DT
end

local function box(x, y, w, h, r)
    love.graphics.push()
    love.graphics.translate(x, y)
    love.graphics.rotate(r or 0)
    Draw.setColor(1, 1, 1, 1)
    love.graphics.rectangle("fill", -w / 2, -h / 2, w, h, 6, 6)
    Draw.setColor(0, 0, 0, 1)
    love.graphics.setLineWidth(3)
    love.graphics.rectangle("line", -w / 2, -h / 2, w, h, 6, 6)
    love.graphics.pop()
end

local function joint(x, y)
    Draw.setColor(0, 0, 0, 1)
    love.graphics.circle("fill", x, y, 4)
    Draw.setColor(1, 1, 1, 1)
    love.graphics.circle("fill", x, y, 2)
end

function PuppetHorse:draw()
    local s = math.sin(self.t * 6)
    -- strings
    love.graphics.setLineWidth(1)
    Draw.setColor(0.1, 0.8, 0.2, 1)
    for _, p in ipairs({ { -60, -90 }, { -10, -40 }, { 40, -40 }, { 70, -30 } }) do
        love.graphics.line(p[1], p[2], p[1] + 10, -self.y - 40)
    end
    -- tail
    Draw.setColor(1, 1, 1, 1)
    love.graphics.setLineWidth(6)
    love.graphics.line(70, -40, 95, -60 + s * 6, 120, -48 + s * 4)
    -- legs (two segments each, swinging)
    local legs = { { -40, 0 }, { -15, 0.6 }, { 35, 1.2 }, { 60, 1.8 } }
    for _, l in ipairs(legs) do
        local a = math.sin(self.t * 6 + l[2]) * 0.4
        local kx, ky = l[1] + math.sin(a) * 26, -10 + math.cos(a) * 26
        box(l[1] + math.sin(a) * 13, -10 + math.cos(a) * 13, 12, 28, -a)
        box(kx, ky + 13, 12, 26, -a * 0.5)
        joint(l[1], -10); joint(kx, ky)
    end
    -- body with bolts
    box(10, -40, 120, 52, 0)
    joint(-30, -40); joint(50, -40)
    -- neck
    box(-55, -62, 26, 50, -0.5)
    Draw.setColor(1, 1, 1, 1)
    love.graphics.setLineWidth(1)
    super.draw(self)
end

return PuppetHorse
