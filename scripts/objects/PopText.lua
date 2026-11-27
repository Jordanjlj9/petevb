-- Short-lived floating text ("BLAM!!", "Swing!!", "CLICK!", "+6%"...).
---@class PopText : Object
local PopText, super = Class(Object)

function PopText:init(text, x, y, color, size, life, rotation)
    super.init(self, x, y)
    self.text = text
    self.color_ = color or { 1, 1, 1 }
    self.font = Assets.getFont("main_mono", size or 16)
    self.life = life or 0.8
    self.t = 0
    self.rotation = rotation or 0
    self.layer = BATTLE_LAYERS and BATTLE_LAYERS["above_bullets"] or 0
end

function PopText:update()
    super.update(self)
    self.t = self.t + DT
    if self.t >= self.life then self:remove() end
end

function PopText:draw()
    local a = 1 - math.max(0, (self.t - self.life * 0.6) / (self.life * 0.4))
    love.graphics.setFont(self.font)
    Draw.setColor(self.color_[1], self.color_[2], self.color_[3], a)
    love.graphics.print(self.text, 0, 0)
    Draw.setColor(1, 1, 1, 1)
    super.draw(self)
end

return PopText
