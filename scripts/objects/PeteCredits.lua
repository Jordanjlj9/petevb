-- The credits after the ending, rebuilt from the credits recording (ScreenRecording 11-30, which
-- carries on from part 4). Time 0 is when Susie's last textbox closes (23.0 in that recording);
-- every time below is in seconds from there, and the credits music (pete_credits.ogg, cut from
-- the recording) is started so that it lines up.
--
--   0.0   black
--   1.3   the logo; 4.4 "Chapter 3 Secret boss (Fan Take)" under it, while the picture behind
--         everything slowly fades in, zoomed right in (x8.4) on the poster of Pete on his rock
--   7.6   the music credits
--  10.6   "Animation by: PooterStapot"; the camera starts pulling back from the poster
--  16.9   "Special thanks to:"
--  19.9   "DELTARUNE by: Toby Fox"
--  29.4   the camera has pulled all the way back: the poster on the wall of a dark room, with
--         the party's paint marks and "MV" under it; "The End"
--  34-47.4 the room fades out, all but the little blue paint heart
--  49.6   the heart pops into a blue SOUL and floats up to the middle (50.8)
--  55.3   a dark theatre fades in behind it, and gold banners fill in, pair by pair (every 2.2 s)
--  73.6   the SOUL grins; 74.5 a gold ring around it
--  75.3   cut to black: "The End?"; 79.4-80.5 it fades
--  81.5   a hand; 82.7 the backstage bird ("Now if you'll excuse me..."), 83.9 "Thank you for
--         watching!"
---@class PeteCredits : Object
local PeteCredits, super = Class(Object)

-- the camera's zoom on the room picture (log of the scale, measured frame by frame) and how
-- bright the picture is, against credits time
local ZOOM = { { 4.0, 2.15 }, { 4.6, 2.130 }, { 5.5, 2.110 }, { 6.5, 2.090 }, { 7.5, 2.060 }, { 8.5, 2.030 },
    { 10.7, 1.930 }, { 11.5, 1.890 }, { 12.5, 1.820 }, { 13.5, 1.750 }, { 14.5, 1.660 }, { 15.5, 1.560 },
    { 17.5, 1.310 }, { 19.5, 1.060 }, { 21.5, 0.800 }, { 23.5, 0.520 }, { 25.5, 0.270 }, { 27.5, 0.080 },
    { 29.4, 0.0 } }
local BRIGHT = { { 4.0, 0 }, { 4.6, 0.024 }, { 5.5, 0.044 }, { 6.5, 0.068 }, { 7.5, 0.097 }, { 8.5, 0.12 },
    { 10.7, 0.2 }, { 11.5, 0.228 }, { 12.5, 0.279 }, { 13.5, 0.34 }, { 14.5, 0.393 }, { 15.5, 0.462 },
    { 17.5, 0.596 }, { 19.5, 0.732 }, { 21.5, 0.80 }, { 23.5, 0.91 }, { 25.5, 0.936 }, { 27.5, 0.94 },
    { 29.4, 0.95 }, { 31, 1 }, { 34, 1 }, { 36, 0.934 }, { 38, 0.80 }, { 40, 0.59 }, { 42, 0.335 },
    { 44, 0.162 }, { 46, 0.065 }, { 47.4, 0 } }
-- the blue heart's flight to the middle (centre x, y; 640x480)
local HEART = { { 49.6, 175.5, 304.0 }, { 49.7, 183.6, 306.7 }, { 49.8, 214.9, 293.8 }, { 50.0, 246.4, 278.0 },
    { 50.2, 278.4, 262.1 }, { 50.4, 301.6, 250.7 }, { 50.6, 315.6, 243.7 }, { 50.8, 320.0, 243.5 } }
-- when each picture of the theatre comes in (they have the SOUL and "The End" in them)
local STAGE = { 55.3, 57.5, 59.7, 61.9, 64.1, 66.3, 68.6, 70.8, 73.0, 73.6, 74.5 }

local function sample(tab, t)
    if t <= tab[1][1] then return tab[1][2] end
    for i = 1, #tab - 1 do
        local a, b = tab[i], tab[i + 1]
        if t <= b[1] then
            local k = (t - a[1]) / (b[1] - a[1])
            return a[2] + (b[2] - a[2]) * k, a[3] and (a[3] + (b[3] - a[3]) * k)
        end
    end
    local l = tab[#tab]
    return l[2], l[3]
end

function PeteCredits:init()
    super.init(self, 0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
    self:setParallax(0, 0)
    self.t = 0
    self.fade = 0 -- 0..1: black over everything (the very end)
    self.cr_scene = Assets.getTexture("credits/scene")
    self.theend = Assets.getTexture("credits/theend")
    self.theend_q = Assets.getTexture("credits/theend_q")
    self.paint_heart = Assets.getTexture("credits/paint_heart")
    self.soul = Assets.getTexture("credits/soul")
    self.cr_stage = {}
    for i = 1, #STAGE do self.cr_stage[i] = Assets.getTexture("credits/stage_" .. i) end
    self.cr_hand = {}
    for i = 1, 12 do self.cr_hand[i] = Assets.getTexture("credits/hand_" .. i) end
    self.bird_box = Assets.getTexture("credits/bird_box")
    self.bird = Assets.getTexture("credits/bird")
    self.bird_thanks = Assets.getTexture("credits/bird_thanks")
end

--- Seconds into the credits (the cutscene waits on this).
function PeteCredits:getTime() return self.t end

--- Whether it has got to the last picture ("Thank you for watching!").
function PeteCredits:isDone() return self.t >= 84.0 end

function PeteCredits:update()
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

local YELLOW = { 1, 1, 0.1, 1 }

function PeteCredits:drawText(t)
    local big = Assets.getFont("main", 32)
    local small = Assets.getFont("main", 16)
    if t >= 1.3 and t < 7.6 then
        Draw.setColor(1, 1, 1, 1)
        centered("deltarune", 168, Assets.getFont("main", 64))
        if t >= 4.4 then
            centered("Chapter 3 Secret boss", 252, big)
            Draw.setColor(1, 1, 0.2, 1)
            centered("(Fan Take)", 295, small)
        end
    elseif t >= 7.6 and t < 10.6 then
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
    elseif t >= 10.6 and t < 16.9 then
        Draw.setColor(1, 1, 1, 1)
        centered("Animation by:", 200, big)
        centered("PooterStapot", 238, big)
    elseif t >= 16.9 and t < 19.9 then
        Draw.setColor(1, 1, 1, 1)
        centered("Special thanks to:", 36, big)
        Draw.setColor(YELLOW)
        centered("\"TerminalRepo\"", 76, big)
        centered("Overall help/feedback", 116, small)
        centered("\"BBpanzu\"", 156, big)
        centered("For giving me life saving advice", 196, small)
        centered("(As always)", 217, small)
        centered("\"WevuGotHacked\"", 257, big)
        centered("For literally saving the entire", 297, small)
        centered("animation file.", 318, small)
        centered("\"XG, Cyndi, Bunger, TerminalRepo\"", 357, big)
        centered("For helping out on saving a corrupted", 397, small)
        centered("animation file.", 418, small)
    elseif t >= 19.9 and t < 23.0 then
        Draw.setColor(1, 1, 1, 1)
        centered("DELTARUNE by:", 164, big)
        centered("Toby Fox", 202, big)
    end
    Draw.setColor(1, 1, 1, 1)
end

function PeteCredits:draw()
    local t = self.t
    Draw.setColor(0, 0, 0, 1)
    love.graphics.rectangle("fill", 0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)

    if t < 55.3 then
        -- the room picture, zoomed on the poster and pulling back
        local b = sample(BRIGHT, t)
        if b > 0 then
            local k = math.exp(sample(ZOOM, t))
            Draw.setColor(b, b, b, 1)
            Draw.draw(self.cr_scene, 320, 240, 0, 2 * k, 2 * k, 160, 120)
        end
        -- the blue paint heart doesn't fade with the room; then it pops into a SOUL and floats up
        if t >= 34 and t < 49.63 then
            Draw.setColor(1, 1, 1, 1)
            Draw.draw(self.paint_heart, 79 * 2, 143 * 2, 0, 2, 2)
        elseif t >= 49.63 then
            local x, y = sample(HEART, t)
            local s = (t < 49.7) and 1.25 or 1
            Draw.setColor(1, 1, 1, 1)
            Draw.draw(self.soul, x, y, 0, s, s, self.soul:getWidth() / 2, self.soul:getHeight() / 2)
        end
        if t >= 29.4 then
            Draw.setColor(1, 1, 1, 1)
            Draw.draw(self.theend, 206, 382)
        end
        self:drawText(t)
    elseif t < 75.3 then
        -- the theatre (each picture already has the SOUL and "The End" in it)
        local n = 1
        for i, at in ipairs(STAGE) do if t >= at then n = i end end
        local a = 1
        if n == 1 then a = math.min(1, (t - 55.3) / 0.3) end
        if a < 1 then
            Draw.setColor(1, 1, 1, 1)
            Draw.draw(self.soul, 320, 243.5, 0, 1, 1, self.soul:getWidth() / 2, self.soul:getHeight() / 2)
            Draw.draw(self.theend, 206, 382)
        end
        Draw.setColor(1, 1, 1, a)
        Draw.draw(self.cr_stage[n], 0, 0)
    elseif t < 80.5 then
        -- "The End?" ("?" fading in), then it all fades away
        local a = 1
        if t > 79.4 then a = math.max(0, 1 - (t - 79.4) / 1.1) end
        Draw.setColor(1, 1, 1, a)
        Draw.draw(self.theend_q, 178, 384)
    elseif t >= 81.5 and t < 82.7 then
        local i = MathUtils.clamp(math.floor((t - 81.5) * 10) + 1, 1, 12)
        Draw.setColor(1, 1, 1, 1)
        Draw.draw(self.cr_hand[i], 0, 0)
    elseif t >= 82.7 then
        local img = self.bird_thanks
        if t < 83.3 then img = self.bird_box elseif t < 83.9 then img = self.bird end
        Draw.setColor(1, 1, 1, 1)
        Draw.draw(img, 0, 0)
    end
    if self.fade > 0 then
        Draw.setColor(0, 0, 0, self.fade)
        love.graphics.rectangle("fill", 0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
    end
    Draw.setColor(1, 1, 1, 1)
    super.draw(self)
end

return PeteCredits
