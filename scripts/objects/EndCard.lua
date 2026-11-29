-- The end card from the end of the video (part 4, 323-333): the game's name, then
-- "Chapter 3 Secret boss (Fan Take)" under it, then the music credits, on a dark background with
-- big faint pixel blocks drifting across it.
---@class EndCard : Object
local EndCard, super = Class(Object)

function EndCard:init()
    super.init(self, 0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
    self:setParallax(0, 0)
    self.page = 1
    self.subtitle = false
    self.t = 0
    -- the background blocks (fixed pattern, slowly scrolling left)
    self.blocks = {}
    local seed = 7
    local function rnd(n)
        seed = (seed * 1103515245 + 12345) % 2147483648
        return seed % n
    end
    for _ = 1, 60 do
        table.insert(self.blocks, { x = rnd(40) * 16, y = rnd(30) * 16, w = (1 + rnd(6)) * 16, h = (1 + rnd(2)) * 16, c = 0.05 + rnd(4) * 0.02 })
    end
end

function EndCard:update()
    super.update(self)
    self.t = self.t + DT
end

local function centered(text, y, font)
    love.graphics.setFont(font)
    love.graphics.print(text, math.floor((SCREEN_WIDTH - font:getWidth(text)) / 2), y)
end

--- "By - " in white, the name in yellow, centred together.
local function byLine(name, y, font)
    love.graphics.setFont(font)
    local a, b = "By - ", name
    local x = math.floor((SCREEN_WIDTH - font:getWidth(a .. b)) / 2)
    Draw.setColor(1, 1, 1, 1)
    love.graphics.print(a, x, y)
    Draw.setColor(1, 1, 0.2, 1)
    love.graphics.print(b, x + font:getWidth(a), y)
end

function EndCard:draw()
    Draw.setColor(0, 0, 0, 1)
    love.graphics.rectangle("fill", 0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
    local scroll = (self.t * 12) % SCREEN_WIDTH
    for _, b in ipairs(self.blocks) do
        Draw.setColor(b.c, b.c, b.c, 1)
        local x = (b.x - scroll) % (SCREEN_WIDTH + 96) - 96
        love.graphics.rectangle("fill", x, b.y, b.w, b.h)
    end
    local big = Assets.getFont("main", 32)
    local small = Assets.getFont("main", 16)
    if self.page == 1 then
        Draw.setColor(1, 1, 1, 1)
        centered("deltarune", 168, Assets.getFont("main", 64))
        if self.subtitle then
            Draw.setColor(1, 1, 1, 1)
            centered("Chapter 3 Secret boss", 252, big)
            Draw.setColor(1, 1, 0.2, 1)
            centered("(Fan Take)", 295, small)
        end
    else
        Draw.setColor(1, 1, 1, 1)
        centered("Boss theme:", 56, big)
        centered("Deltarune - FRIEND INSIDE ME", 94, big)
        centered("Last Rodeo Mix!~", 132, big)
        byLine("ShadowKristal", 170, big)
        Draw.setColor(1, 1, 1, 1)
        centered("\"That's All Folks\"", 286, big)
        byLine("Cyndi", 324, big)
        Draw.setColor(1, 1, 0.2, 1)
        centered("(Link to their channels in the description, please do support em!)", 402, small)
    end
    Draw.setColor(1, 1, 1, 1)
    super.draw(self)
end

return EndCard
