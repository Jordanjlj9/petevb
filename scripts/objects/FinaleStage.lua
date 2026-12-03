-- The "GRAND FINALE" stage (part 4, 113.6-143.4): black stage, two brown spotlights with cowboy
-- Susie (left) and cowboy Ralsei (right), skeleton hands holding revolvers at both edges, and the
-- Pete's announcer lines along the bottom (grey, lighting up yellow word by word).
-- Every time here is a recording time (seconds into part 4); `t0` is the recording time that
-- matches the moment this object is created.
---@class FinaleStage : Object
local FinaleStage, super = Class(Object)

-- The captions along the bottom come from finale_captions.lua in the mod's main folder, so the
-- words can be changed there without touching any code.
local LYRICS = modRequire("finale_captions")

-- The website version has a Captions box on its start screen: the page writes what was typed there
-- to this file before the game starts. One caption per line, in order; a blank line keeps the one
-- from finale_captions.lua. (Other versions don't have the file, so nothing changes there.)
local function loadTypedCaptions()
    local ok, f = pcall(io.open, "/pete_captions.txt", "r")
    if not ok or not f then return end
    local i = 0
    for text in f:lines() do
        i = i + 1
        text = text:gsub("[\r\n]", ""):gsub("^%s+", ""):gsub("%s+$", "")
        if LYRICS[i] and text ~= "" then LYRICS[i][3] = text end
    end
    f:close()
    return i
end
do
    local n = loadTypedCaptions()
    if n then print("[petevb] typed finale captions: " .. n .. " lines") end
end

-- what Susie and Ralsei do (both in sync): {time, frames, seconds per frame, loop, Susie mirrored}
-- (frame-matched at 10 fps, r4 113.6-142.6: the poses, then their dance loops; at 116.6 Susie turns
-- round the other way to gawp at the revolver coming in on her side)
local POSES = {
    { 113.6, "pose", { 1 }, 1, false },
    { 114.0, "pose", { 2 }, 1, false },
    { 115.9, "pose", { 3 }, 1, false },
    { 116.6, "pose", { 2 }, 1, false, true },
    { 118.2, "idle", { 1 }, 1, false },
    { 119.8, "idle", { 2, 3, 4, 5 }, 0.1, false },
    -- (they hold the last idle frame until the tap dance starts: full video 683.21 = r4 124.0)
    { 124.0, "b", { 1, 2, 3, 4, 5, 6, 7, 8, 9, 10 }, 1 / 13, true },
    { 127.1, "c", { 1, 2, 3, 4, 5 }, 0.08, true },
    { 130.6, "d", { 1, 2, 3, 4, 5 }, 0.08, true },
    { 137.2, "e", { 1, 2, 3, 4, 5, 6, 7, 8 }, 1 / 13, true },
}
local SUSIE_X, RALSEI_X, FLOOR_Y = 103, 537, 332

function FinaleStage:init(t0)
    super.init(self, 0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
    loadTypedCaptions()
    self.t = t0
    self.layer = BATTLE_LAYERS["below_arena"] + 10
    self.font = Assets.getFont("main_mono", 21)
    self.spot = Assets.getTexture("battle/spotlight")
    self.hand = Assets.getTexture("finale/revolver")
    self.alpha = 1
    self.hands_in = 0
    self.recoil = { [-1] = 0, [1] = 0 }
    self.puffs = {}
end

function FinaleStage:currentPose()
    local cur = POSES[1]
    for _, p in ipairs(POSES) do
        if self.t >= p[1] then cur = p end
    end
    local frames = cur[3]
    local i = math.floor((self.t - cur[1]) / cur[4])
    if cur[5] then i = i % #frames else i = math.min(i, #frames - 1) end
    return cur[2], frames[i + 1], cur[6]
end

function FinaleStage:update()
    super.update(self)
    self.t = self.t + DT
    -- the revolver hands slide in at the edges (116.7, just before the box appears)
    if self.t >= 116.7 then self.hands_in = math.min(1, self.hands_in + DT * 4) end
    for side, r in pairs(self.recoil) do
        if r > 0 then self.recoil[side] = math.max(0, r - DT / 0.45) end
    end
    for i = #self.puffs, 1, -1 do
        local p = self.puffs[i]
        p.t = p.t + DT
        if p.t > 0.5 then table.remove(self.puffs, i) end
    end
end

--- One of the revolvers goes off (the finale wave calls this as it kicks out a gold casing): the
--- gun kicks up and a streak of smoke blows across into the face of whoever's under that
--- spotlight (r4 127.33: Susie), with a wisp rising off the barrel.
function FinaleStage:handFire(side)
    self.recoil[side] = 1
    Assets.playSound("bigcut", 0.35)
    table.insert(self.puffs, { side = side, t = 0 })
end

local function drawChar(name, cx, flip)
    local tex = Assets.getTexture("party/" .. name)
    if not tex then return end
    if flip then
        -- (turned round she stands a little further right, r4 116.6-118.2)
        Draw.draw(tex, cx + tex:getWidth() + 17, FLOOR_Y - tex:getHeight() * 2 + 3, 0, -2, 2)
    else
        Draw.draw(tex, cx - tex:getWidth(), FLOOR_Y - tex:getHeight() * 2, 0, 2, 2)
    end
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
    local set, frame, flip_susie = self:currentPose()
    drawChar("susie_cb_" .. set .. "_" .. frame, SUSIE_X, flip_susie)
    drawChar("ralsei_cb_" .. set .. "_" .. frame, RALSEI_X)
    -- skeleton hands with revolvers at both edges (kicking up when they fire)
    -- (r4: at rest each gun is tipped ~15 degrees down at the face under that spotlight, held by
    -- the skeleton fingers right at the screen edge, hammer up. When it fires it kicks up ~30
    -- degrees and back out past the edge, then eases back in over ~0.45 s.)
    if self.hands_in > 0 then
        local off = (1 - self.hands_in) * 80
        for _, side in ipairs({ -1, 1 }) do
            local k = self.recoil[side]
            k = k * k * (3 - 2 * k)
            local x = side < 0 and (4 - off - 38 * k) or (SCREEN_WIDTH - 4 + off + 38 * k)
            local r = (0.26 - 0.8 * k) * -side
            Draw.draw(self.hand, x, 258 - 6 * k, r, -side, 1, 43, 42)
        end
    end
    -- the smoke from a shot, blowing into the face under that spotlight, and a wisp off the barrel
    for _, p in ipairs(self.puffs) do
        local f = math.min(5, 1 + math.floor(p.t / 0.08))
        local tex = Assets.getTexture("bullets/streak_" .. f)
        if tex then
            local s = p.side
            local cx = s < 0 and SUSIE_X or RALSEI_X
            local x0 = s < 0 and 34 or SCREEN_WIDTH - 34
            Draw.setColor(1, 1, 1, a * math.max(0, 1 - p.t / 0.5))
            -- (r4 127.33-127.5: from the gun down into her face)
            local ang = math.atan2(255 - 228, (cx - 8 * s) - x0)
            Draw.draw(tex, x0, 228, ang, 1.6, 2, 0, tex:getHeight() / 2)
            -- and straight up off the barrel
            Draw.draw(tex, x0 + 6 * -s, 205 - p.t * 40, -math.pi / 2 - 0.35 * s, 1.4, 1.6, 0, tex:getHeight() / 2)
            Draw.setColor(1, 1, 1, a)
        end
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
        -- (a long line is squeezed to fit the screen)
        local sc = math.min(1, 620 / math.max(1, self.font:getWidth(full)))
        local x = math.floor(318 - self.font:getWidth(full) * sc / 2)
        local lit = #words
        if line[2] > line[1] then
            lit = math.floor((self.t - line[1]) / (line[2] - line[1]) * (#words - 1)) + 1
        end
        local cx = x
        for i, w in ipairs(words) do
            if i <= lit then Draw.setColor(1, 1, 0, a) else Draw.setColor(0.5, 0.5, 0.5, a) end
            love.graphics.print(w, cx, 444, 0, sc, 1)
            cx = cx + self.font:getWidth(w .. " ") * sc
        end
    end
    Draw.setColor(1, 1, 1, 1)
    super.draw(self)
end

return FinaleStage
