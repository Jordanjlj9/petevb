-- The long white worm from the boot (turn 2). It has a head at each end and a thick wavy body.
-- `top` is where the upper head is, `bottom` where the lower end is (both screen y). While it is
-- still coming out of the boot the lower end is hidden in the boot; afterwards the lower head
-- hangs at `bottom` (upside down), turns sideways to spit, and is pulled back up.
local BootWorm, super = Class(Bullet)

local THICK = 38     -- body thickness (recording: a 59 px wide band, 10 px either way)
local AMP = 10
local WAVE = 63      -- wavelength; the wave dwells a little at each side (rounded square wave)

function BootWorm:init(cx, top, bottom)
    super.init(self, cx, 0)
    self:setScale(1) -- everything below is in screen pixels
    self.cx = cx
    self.top = top
    self.bottom = bottom
    self.phase = 0
    self.sway = 0          -- lower head sideways offset
    self.lower_head = false
    self.side = false      -- lower head turned sideways (spitting)
    self.damage = 18
    self.remove_offscreen = false
    self.layer = BATTLE_LAYERS["bullets"]

    self.head = Sprite("bullets/snake", 0, 0)
    self.head:setOrigin(0.5, 1)
    self.head:setScale(2)
    self.head:play(0.1, true)
    self:addChild(self.head)

    self.tail = Sprite("bullets/snake", 0, 0)
    self.tail:setOrigin(0.5, 1)
    self.tail:setScale(2)
    self.tail.rotation = math.pi
    self.tail:play(0.1, true)
    self.tail.visible = false
    self:addChild(self.tail)

    self.collider = Hitbox(self, -26, 0, 52, 1)
end

function BootWorm:offsetAt(y)
    local v = math.sin((y + self.phase) / WAVE * math.pi * 2) * 1.3
    return MathUtils.clamp(v, -1, 1) * AMP
end

function BootWorm:setSide(side)
    if side == self.side then return end
    self.side = side
    if side then
        -- (part 2, 76.1) it turns its head sideways in one frame: snout to the left, the back of
        -- its head still joined to the body above and the whiskers hanging down on the right
        -- (the sheet's sideways frames, upside down)
        self.tail:setAnimation({ "bullets/snake_b", 0.08, true, frames = { 5, 6, 7, 8, 9, 10 } })
        self.tail.rotation = 0
        self.tail:setOrigin(0.5, 0.5)
        self.tail.scale_y = -2
    else
        self.tail:setSprite("bullets/snake")
        self.tail:play(0.1, true)
        self.tail.rotation = math.pi
        self.tail:setOrigin(0.5, 1)
        self.tail.scale_y = 2
    end
end

function BootWorm:update()
    super.update(self)
    local top, bottom = self.top, self.bottom
    self.head.x = self:offsetAt(top)
    self.head.y = top + 4
    self.head.visible = top > -90
    self.tail.visible = self.lower_head
    if self.lower_head then
        -- (sideways: video F 244.7, the head's blob at x 279-368, y 104-148)
        self.tail.x = self:offsetAt(bottom) + self.sway
        self.tail.y = self.side and (bottom + 6) or (bottom - 4)
    end
    local h = math.max(1, bottom - top)
    self.collider = Hitbox(self, -26, top, 52, h)
end

function BootWorm:draw()
    local top, bottom = math.max(self.top, -20), self.bottom
    if bottom > top then
        Draw.setColor(1, 1, 1, 1)
        local span = math.max(1, bottom - top)
        for y = top, bottom, 2 do
            -- the lower head swings the end of the body with it
            local k = self.lower_head and math.max(0, 1 - (bottom - y) / 120) or 0
            local off = self:offsetAt(y) + self.sway * k
            love.graphics.rectangle("fill", off - THICK / 2, y, THICK, 2)
        end
    end
    Draw.setColor(1, 1, 1, 1)
    super.draw(self)
end

return BootWorm
