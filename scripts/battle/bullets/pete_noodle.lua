-- The long white wiggly creature that climbs out of the boot, with its head on top.
-- Drawn as a thick wavy white column; the head uses the snake sprites from the sheet.
local Noodle, super = Class(Bullet)

function Noodle:init(x, bottom_y)
    super.init(self, x, bottom_y)
    self.base_y = bottom_y
    self.top_y = bottom_y       -- grows upward
    self.target_top = -40
    self.wiggle = 0
    self.sway = 0
    self.damage = 18
    self.head = Sprite("bullets/snake", 0, 0)
    self.head:setOrigin(0.5, 0.5)
    self.head:setScale(2)
    self.head:play(0.1, true)
    self:addChild(self.head)
    self.collider = Hitbox(self, -14, 0, 28, 1)
end

function Noodle:update()
    self.wiggle = self.wiggle + DTMULT * 0.35
    self.top_y = MathUtils.approach(self.top_y, self.target_top, 14 * DTMULT)
    local h = self.base_y - self.top_y
    self.collider = Hitbox(self, -14 + self.sway, -h, 28, h)
    self.head.x = self.sway + math.sin(self.wiggle) * 8
    self.head.y = -h
    super.update(self)
end

function Noodle:draw()
    local h = self.base_y - self.top_y
    if h > 1 then
        Draw.setColor(1, 1, 1, 1)
        local seg = 6
        for yy = 0, h, seg do
            local off = math.sin(self.wiggle + yy * 0.08) * 8 + self.sway * (yy / math.max(h, 1))
            love.graphics.rectangle("fill", off - 13, -yy - seg, 26, seg + 1)
        end
    end
    super.draw(self)
end

return Noodle
