-- The title menu shown when the game starts:
--   Play the fight     the whole thing, from the intro
--   Weird route        the other video ("Friends Till The End"), as far as it's built
--   Attack practice    pick any one of Pete's attacks and fight just that, as many times as you
--                      like (you can't die; ACT > "Stop practice" brings you back here)
-- Arrow keys to move, [Z]/[Enter] to pick, [X]/[Shift] to go back.
---@class PeteMenu : Object
local PeteMenu, super = Class(Object)

-- the attacks, in the order they come in the fight: { name on the menu, wave }
PETE_PRACTICE_LIST = {
    { "Lock and loaded",        "pete_lockandloaded" },
    { "IT'S MY BOOT!",          "pete_boot" },
    { "Holes into ya",          "pete_holes" },
    { "YEE-HAW!",               "pete_yeehaw" },
    { "Onwards my steed!",      "pete_horse" },
    { "Let's make some noise!", "pete_noise" },
    { "DRAW!",                  "pete_draw" },
    { "Tighten your boots",     "pete_bootstomp" },
    { "Ready. Aim. FIRE!",      "pete_fire" },
    { "The Grand Finale",       "pete_finale" },
}

function PeteMenu:init()
    super.init(self, 0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
    self.layer = 10000
    self:setParallax(0, 0)
    self.page = "main"
    self.sel = 1
    self.choice = nil
    self.t = 0
    self.alpha = 0
    self.title_font = Assets.getFont("main_mono", 64)
    self.font = Assets.getFont("main_mono", 32)
    self.small = Assets.getFont("main_mono", 16)
    self.heart = Assets.getTexture("player/heart_menu")
end

function PeteMenu:options()
    if self.page == "main" then
        return { "Play the fight", "Attack practice", "Weird route (in progress)" }
    end
    local list = {}
    for _, a in ipairs(PETE_PRACTICE_LIST) do table.insert(list, a[1]) end
    table.insert(list, "Back")
    return list
end

function PeteMenu:update()
    super.update(self)
    self.t = self.t + DT
    if self.choice then
        self.alpha = math.max(0, self.alpha - DT * 4)
        return
    end
    self.alpha = math.min(1, self.alpha + DT * 4)
    if self.t < 0.2 then return end
    local opts = self:options()
    if Input.pressed("up") then
        self.sel = (self.sel - 2) % #opts + 1
        Assets.playSound("ui_move")
    elseif Input.pressed("down") then
        self.sel = self.sel % #opts + 1
        Assets.playSound("ui_move")
    elseif Input.pressed("confirm") then
        Assets.playSound("ui_select")
        if self.page == "main" then
            if self.sel == 1 then
                self.choice = { kind = "play" }
            elseif self.sel == 3 then
                self.choice = { kind = "weird" }
            else
                self.page = "practice"
                self.sel = 1
            end
        elseif self.sel > #PETE_PRACTICE_LIST then
            self.page = "main"
            self.sel = 2
        else
            local a = PETE_PRACTICE_LIST[self.sel]
            self.choice = { kind = "practice", name = a[1], wave = a[2], index = self.sel }
        end
    elseif Input.pressed("cancel") and self.page == "practice" then
        Assets.playSound("ui_cancel")
        self.page = "main"
        self.sel = 2
    end
end

local function centered(font, text, y, sx)
    sx = sx or 1
    love.graphics.print(text, SCREEN_WIDTH / 2, y, 0, sx, sx, font:getWidth(text) / 2, 0)
end

function PeteMenu:draw()
    local a = self.alpha
    Draw.setColor(0, 0, 0, 1)
    love.graphics.rectangle("fill", 0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
    local opts = self:options()
    if self.page == "main" then
        love.graphics.setFont(self.title_font)
        Draw.setColor(1, 1, 1, a)
        centered(self.title_font, "PETE N VB", 96)
        love.graphics.setFont(self.small)
        Draw.setColor(0.6, 0.6, 0.6, a)
        centered(self.small, "a DELTARUNE fan fight, remade in Kristal", 172)
        love.graphics.setFont(self.font)
        for i, o in ipairs(opts) do
            local y = 268 + (i - 1) * 48
            if i == self.sel then Draw.setColor(1, 1, 0, a) else Draw.setColor(1, 1, 1, a) end
            love.graphics.print(o, 236, y)
            if i == self.sel then
                Draw.setColor(1, 1, 1, a)
                Draw.draw(self.heart, 200, y + 8, 0, 2, 2)
            end
        end
        love.graphics.setFont(self.small)
        Draw.setColor(0.45, 0.45, 0.45, a)
        centered(self.small, "[Z] select    [X] back", 440)
    else
        love.graphics.setFont(self.font)
        Draw.setColor(1, 1, 1, a)
        centered(self.font, "ATTACK PRACTICE", 28)
        love.graphics.setFont(self.small)
        Draw.setColor(0.6, 0.6, 0.6, a)
        centered(self.small, "You can't lose. ACT > Stop practice to come back here.", 68)
        love.graphics.setFont(self.font)
        for i, o in ipairs(opts) do
            local y = 96 + (i - 1) * 31
            if i == #opts then y = y + 8 end
            if i == self.sel then Draw.setColor(1, 1, 0, a) else Draw.setColor(1, 1, 1, a) end
            love.graphics.print(o, 170, y)
            if i == self.sel then
                Draw.setColor(1, 1, 1, a)
                Draw.draw(self.heart, 134, y + 8, 0, 2, 2)
            end
        end
    end
    Draw.setColor(1, 1, 1, 1)
    super.draw(self)
end

return PeteMenu
