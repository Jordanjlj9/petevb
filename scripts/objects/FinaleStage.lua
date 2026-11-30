-- The "GRAND FINALE" stage (part 4, 113.6-143.4): black stage, two brown spotlights with cowboy
-- Susie (left) and cowboy Ralsei (right), skeleton hands holding revolvers at both edges, and the
-- Pete's announcer lines along the bottom (grey, lighting up yellow word by word).
-- Every time here is a recording time (seconds into part 4); `t0` is the recording time that
-- matches the moment this object is created.
---@class FinaleStage : Object
local FinaleStage, super = Class(Object)

-- line start, line fully lit, text. The timings are the recording's (4 fps); the words are Pete's
-- own announcer patter, written for this game (the recording's captions are the lyrics of the fan
-- song, which aren't reproduced here).
local LYRICS = {
    { 114.0, 114.5, "Howdy, howdy!" },
    { 115.0, 115.0, "Step right up!" },
    { 116.0, 117.25, "It's the BIIIIIIIIG SHOWDOWN!" },
    { 118.0, 119.5, "Hold onto yer hats, folks!" },
    { 120.25, 123.0, "My little pardner's in the spotlight!" },
    { 124.0, 124.25, "Round 'em up!" },
    { 124.5, 125.0, "Don't be shy now!" },
    { 125.5, 126.0, "Pick a volunteer!" },
    { 126.25, 126.75, "Any one'll do!" },
    { 127.0, 127.75, "Give us a holler!" },
    { 128.0, 128.5, "Stomp them boots!" },
    { 129.0, 129.25, "Can ya feel it?" },
    { 129.5, 130.25, "Here we go-o!" },
    { 130.5, 131.75, "Twirl that Lightner like a lasso!" },
    { 132.25, 133.5, "Keep 'em up off the dang ground!" },
    { 133.75, 134.25, "Up high!" },
    { 134.5, 135.0, "Down low!" },
    { 135.25, 136.0, "Now watch real close!" },
    { 136.25, 136.75, "YEE-HAW!", 137.0 },
    { 137.5, 138.5, "Ridin' high on the range!" },
    { 138.75, 140.25, "Spinnin' round like a tumbleweed in a twister!!!" },
    { 140.5, 141.75, "Now settle up, it's time to pay yer dues!" },
    { 142.0, 142.5, "And as fer me...!" },
    { 142.75, 143.25, "I'LL BE TAKIN' YER", 143.5 },
}

-- what Susie and Ralsei do (both in sync): {time, frames, seconds per frame, loop}
local POSES = {
    { 113.6, "idle", { 1 }, 1, false },
    { 114.1, "pose", { 2 }, 1, false },
    { 116.0, "pose", { 3 }, 1, false },
    { 116.6, "pose", { 2 }, 1, false },
    { 118.4, "idle", { 1 }, 1, false },
    { 119.7, "idle", { 1, 2, 3, 4, 5, 6 }, 0.15, false },
    { 124.0, "b", { 1, 2, 3, 4, 5, 6, 7, 8, 9, 10 }, 1 / 13, true },
    { 126.8, "idle", { 6 }, 1, false },
    { 127.3, "c", { 5, 4, 3, 2, 1 }, 0.1, true },
    { 130.4, "idle", { 6 }, 1, false },
    { 130.6, "d", { 5, 4, 3, 2, 1 }, 0.1, true },
    { 137.2, "e", { 1, 2, 3, 4, 5, 6, 7, 8 }, 1 / 13, true },
}

local SUSIE_X, RALSEI_X, FLOOR_Y = 103, 537, 332

function FinaleStage:init(t0)
    super.init(self, 0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
    self.t = t0
    self.layer = BATTLE_LAYERS["below_arena"] + 10
    self.font = Assets.getFont("main_mono", 21)
    self.spot = Assets.getTexture("battle/spotlight")
    self.hand = Assets.getTexture("finale/revolver")
    self.alpha = 1
    self.hands_in = 0
end

function FinaleStage:currentPose()
    local cur = POSES[1]
    for _, p in ipairs(POSES) do
        if self.t >= p[1] then cur = p end
    end
    local frames = cur[3]
    local i = math.floor((self.t - cur[1]) / cur[4])
    if cur[5] then i = i % #frames else i = math.min(i, #frames - 1) end
    return cur[2], frames[i + 1]
end

function FinaleStage:update()
    super.update(self)
    self.t = self.t + DT
    -- the revolver hands slide in at the edges when the box appears
    if self.t >= 117.0 then self.hands_in = math.min(1, self.hands_in + DT * 4) end
end

local function drawChar(name, cx)
    local tex = Assets.getTexture("party/" .. name)
    if not tex then return end
    Draw.draw(tex, cx - tex:getWidth(), FLOOR_Y - tex:getHeight() * 2, 0, 2, 2)
end

function FinaleStage:draw()
    local a = self.alpha
    if a <= 0 then return end
    -- spotlights (cone + white floor), the sheet's spotlight at 2x
    Draw.setColor(1, 1, 1, a)
    for _, cx in ipairs({ SUSIE_X, RALSEI_X }) do
        Draw.draw(self.spot, cx - 62, FLOOR_Y + 20 - 352, 0, 2, 2)
    end
    -- Susie and Ralsei in their cowboy outfits
    local set, frame = self:currentPose()
    drawChar("susie_cb_" .. set .. "_" .. frame, SUSIE_X)
    drawChar("ralsei_cb_" .. set .. "_" .. frame, RALSEI_X)
    -- skeleton hands with revolvers at both edges
    if self.hands_in > 0 then
        local off = (1 - self.hands_in) * 80
        Draw.draw(self.hand, -46 - off, 205, 0, 1, 1)
        Draw.draw(self.hand, SCREEN_WIDTH + 46 + off, 205, 0, -1, 1)
    end
    -- the announcer line, lighting up word by word
    local line
    for _, l in ipairs(LYRICS) do
        if self.t >= l[1] then line = l end
    end
    if line and self.t < (line[4] or math.huge) then
        love.graphics.setFont(self.font)
        local words = {}
        for w in line[3]:gmatch("%S+") do table.insert(words, w) end
        local full = line[3]
        local x = math.floor(318 - self.font:getWidth(full) / 2)
        local lit = #words
        if line[2] > line[1] then
            lit = math.floor((self.t - line[1]) / (line[2] - line[1]) * (#words - 1)) + 1
        end
        local cx = x
        for i, w in ipairs(words) do
            if i <= lit then Draw.setColor(1, 1, 0, a) else Draw.setColor(0.5, 0.5, 0.5, a) end
            love.graphics.print(w, cx, 444)
            cx = cx + self.font:getWidth(w .. " ")
        end
    end
    Draw.setColor(1, 1, 1, 1)
    super.draw(self)
end

return FinaleStage
