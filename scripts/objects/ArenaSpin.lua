-- The spinning green-box afterimages seen when Pete's attacks start and end.
---@class ArenaSpin : Object
local ArenaSpin, super = Class(Object)

---@param x number center x
---@param y number center y
---@param size number box size
---@param reverse boolean spin out instead of in
function ArenaSpin:init(x, y, size, reverse)
    super.init(self, x, y)
    self.size = size or 142
    self.reverse = reverse
    self.t = 0
    self.duration = 0.45
    self.layer = BATTLE_LAYERS["above_arena"]
end

function ArenaSpin:update()
    super.update(self)
    self.t = self.t + DT
    if self.t >= self.duration then
        self:remove()
    end
end

function ArenaSpin:draw()
    local p = math.min(self.t / self.duration, 1)
    if self.reverse then p = 1 - p end
    love.graphics.setLineWidth(3)
    for i = 0, 5 do
        local a = (1 - p) * (math.pi * 0.9) - i * 0.12 * (1 - p)
        local s = self.size * (0.35 + 0.65 * p)
        Draw.setColor(0, 0.75, 0, (1 - i / 6) * (1 - p * 0.6))
        love.graphics.push()
        love.graphics.rotate(a)
        love.graphics.rectangle("line", -s / 2, -s / 2, s, s)
        love.graphics.pop()
    end
    love.graphics.setLineWidth(1)
    Draw.setColor(1, 1, 1, 1)
    super.draw(self)
end

return ArenaSpin
