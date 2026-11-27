-- Black end card from the end of the video (part 4, 323-333): the game's name with
-- "Chapter 3 Secret boss (Fan Take)", then the music credits.
---@class EndCard : Object
local EndCard, super = Class(Object)

function EndCard:init()
    super.init(self, 0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
    self:setParallax(0, 0)
    self.page = 1
    self.alpha = 1
end

function EndCard:draw()
    Draw.setColor(0, 0, 0, 1)
    love.graphics.rectangle("fill", 0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
    if self.page == 1 then
        love.graphics.setFont(Assets.getFont("main_mono", 64))
        Draw.setColor(1, 1, 1, 1)
        love.graphics.printf("deltarune", 0, 170, SCREEN_WIDTH, "center")
        love.graphics.setFont(Assets.getFont("main_mono", 21))
        love.graphics.printf("Chapter 3 Secret boss", 0, 250, SCREEN_WIDTH, "center")
        love.graphics.setFont(Assets.getFont("main_mono", 12))
        love.graphics.printf("(Fan Take)", 0, 276, SCREEN_WIDTH, "center")
    else
        love.graphics.setFont(Assets.getFont("main_mono", 24))
        Draw.setColor(1, 1, 1, 1)
        love.graphics.printf("Boss theme:\nDeltarune - FRIEND INSIDE ME\nLast Rodeo Mix!~", 0, 70, SCREEN_WIDTH, "center")
        Draw.setColor(1, 1, 0, 1)
        love.graphics.printf("By - ShadowKristal", 0, 160, SCREEN_WIDTH, "center")
        Draw.setColor(1, 1, 1, 1)
        love.graphics.printf("\"That's All Folks\"", 0, 230, SCREEN_WIDTH, "center")
        Draw.setColor(1, 1, 0, 1)
        love.graphics.printf("By - Cyndi", 0, 258, SCREEN_WIDTH, "center")
        Draw.setColor(1, 1, 1, 1)
        love.graphics.setFont(Assets.getFont("main_mono", 12))
        love.graphics.printf("Pete n VB fight, sprites and animation by PootStablook / PooterStapot", 0, 340, SCREEN_WIDTH, "center")
        Draw.setColor(1, 1, 0, 1)
        love.graphics.printf("(Link to their channels in the description, please do support em!)", 0, 452, SCREEN_WIDTH, "center")
    end
    Draw.setColor(1, 1, 1, 1)
    super.draw(self)
end

return EndCard
