-- A plain card on black. With a title: title + grey body, waits for [Z]. With opts.plain: just
-- the body (white; "[color:red]" turns the rest red) at opts.y, and opts.auto seconds on screen.
---@class WeirdCard : Object
local WeirdCard, super = Class(Object)

function WeirdCard:init(title, body, opts)
    super.init(self, 0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
    self:setParallax(0, 0)
    self.layer = 10000
    self.title, self.body = title, body
    self.opts = opts or {}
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
        if self.opts.auto then
            if self.t > self.opts.auto then self.leaving = true end
        elseif self.t > 0.6 and Input.pressed("confirm") then
            self.leaving = true
        end
    end
end

function WeirdCard:draw()
    Draw.setColor(0, 0, 0, 1)
    love.graphics.rectangle("fill", 0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
    if self.opts.plain then
        local font = self.opts.big and self.big or self.small
        local sc = self.opts.big and 1.5 or 1
        love.graphics.setFont(font)
        local a, b = self.body:match("^(.-)%[color:red%](.*)$")
        a, b = a or self.body, b or ""
        local w = (font:getWidth(a) + font:getWidth(b)) * sc
        local x = SCREEN_WIDTH / 2 - w / 2
        local y = self.opts.y or 220
        Draw.setColor(1, 1, 1, self.alpha)
        love.graphics.print(a, x, y, 0, sc, sc)
        Draw.setColor(1, 0, 0, self.alpha)
        love.graphics.print(b, x + font:getWidth(a) * sc, y, 0, sc, sc)
    else
        Draw.setColor(1, 1, 1, self.alpha)
        love.graphics.setFont(self.big)
        love.graphics.printf(self.title, 0, 150, SCREEN_WIDTH, "center")
        love.graphics.setFont(self.small)
        Draw.setColor(0.75, 0.75, 0.75, self.alpha)
        love.graphics.printf(self.body, 40, 210, SCREEN_WIDTH - 80, "center")
    end
    Draw.setColor(1, 1, 1, 1)
    super.draw(self)
end

return WeirdCard
