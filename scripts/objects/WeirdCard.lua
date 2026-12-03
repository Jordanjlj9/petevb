-- A plain title card (white on black) that waits for [Z] and then fades out.
---@class WeirdCard : Object
local WeirdCard, super = Class(Object)

function WeirdCard:init(title, body)
    super.init(self, 0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
    self:setParallax(0, 0)
    self.layer = 10000
    self.title, self.body = title, body
    self.t = 0
    self.alpha = 0
    self.leaving = false
    self.done = false
    self.big = Assets.getFont("main_mono", 32)
    self.small = Assets.getFont("main", 32)
end

function WeirdCard:update()
    super.update(self)
    self.t = self.t + DT
    if self.leaving then
        self.alpha = math.max(0, self.alpha - DT * 3)
        if self.alpha <= 0 then self.done = true end
    else
        self.alpha = math.min(1, self.alpha + DT * 3)
        if self.t > 0.6 and Input.pressed("confirm") then self.leaving = true end
    end
end

function WeirdCard:draw()
    Draw.setColor(0, 0, 0, 1)
    love.graphics.rectangle("fill", 0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
    Draw.setColor(1, 1, 1, self.alpha)
    love.graphics.setFont(self.big)
    love.graphics.printf(self.title, 0, 150, SCREEN_WIDTH, "center")
    love.graphics.setFont(self.small)
    Draw.setColor(0.75, 0.75, 0.75, self.alpha)
    love.graphics.printf(self.body, 40, 210, SCREEN_WIDTH - 80, "center")
    Draw.setColor(1, 1, 1, 1)
    super.draw(self)
end

return WeirdCard
