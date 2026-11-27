-- Pete's giant head from the finale (part 4, 143.5-172.5) plus the revolvers floating at the
-- sides, the "SOUL" title, the hit effects (SLAM! / POW! / KA-BLAM!, green splat) and VB rising
-- at the end. The head plays the sheet's frames (finale/head_1..106) the way the recording does:
--   intro 6-74, letters 80-89 (loop), shots 35,36,37,39,18,19,26,27,28 (loop), hurt 102-106.
---@class FinaleHead : Object
local FinaleHead, super = Class(Object)

local HEAD_X, HEAD_Y = 212, 56 -- top-left of the head (sheet frame at 2x)

local SEQS = {
    intro = { frames = {}, speed = 1 / 14, loop = false },
    letters = { frames = { 80, 81, 82, 83, 84, 85, 86, 87, 88, 89 }, speed = 0.1, loop = true },
    shots = { frames = { 35, 36, 37, 39, 18, 19, 26, 27, 28 }, speed = 0.1, loop = true },
    hurt = { frames = { 102, 103, 104, 105, 106 }, speed = 0.1, loop = false },
    turn = { frames = { 24, 51, 79 }, speed = 0.1, loop = false },
    dark = { frames = { 105, 106 }, speed = 0.4, loop = false },
}
for f = 6, 74 do table.insert(SEQS.intro.frames, f) end

function FinaleHead:init()
    super.init(self, 0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
    self.layer = BATTLE_LAYERS["below_arena"] + 20
    self.seq = "intro"
    self.seq_t = 0
    self.guns = 2
    self.gun_t = 0
    self.texts = {}
    self.soul_text = 0
    self.blob = nil
    self.vb_y = nil
    self.darken = 0
    self.white = 0
end

function FinaleHead:play(seq)
    self.seq = seq
    self.seq_t = 0
end

function FinaleHead:getFrame()
    local s = SEQS[self.seq]
    local i = math.floor(self.seq_t / s.speed)
    if s.loop then i = i % #s.frames else i = math.min(i, #s.frames - 1) end
    return s.frames[i + 1]
end

--- Where shots leave from / hit (the middle of the face).
function FinaleHead:getCenter()
    return HEAD_X + 107, HEAD_Y + 150
end

function FinaleHead:hit(n)
    self:play("hurt")
    local names = { "finale/fx_slam", "finale/fx_pow", "finale/fx_blam" }
    table.insert(self.texts, { tex = names[math.min(n, 3)], x = 420 - (n - 1) * 30, y = 120 + (n - 1) * 20, t = 0, ka = n >= 3 })
    self.blob = { t = 0 }
end

function FinaleHead:update()
    super.update(self)
    self.seq_t = self.seq_t + DT
    self.gun_t = self.gun_t + DT
    if self.soul_text > 0 then self.soul_text = self.soul_text - DT end
    for i = #self.texts, 1, -1 do
        local tx = self.texts[i]
        tx.t = tx.t + DT
        if tx.t > 1.2 then table.remove(self.texts, i) end
    end
    if self.blob then
        self.blob.t = self.blob.t + DT
        if self.blob.t > 1.0 then self.blob = nil end
    end
end

function FinaleHead:draw()
    -- revolvers at the sides, bobbing
    local gun = Assets.getTexture("finale/revolver")
    local spots = { { 40, 250 }, { 600, 250 }, { 110, 290 }, { 530, 290 } }
    for i = 1, self.guns do
        local s = spots[i]
        local bob = math.sin(self.gun_t * 3 + i) * 4
        local flip = s[1] > 320 and -1 or 1
        Draw.setColor(1, 1, 1, 1)
        Draw.draw(gun, s[1], s[2] + bob, 0, 0.6 * flip, 0.6, 50, 44)
    end

    -- the head
    if not self.hide_head then
        local tex = Assets.getTexture("finale/head_" .. self:getFrame())
        local d = 1 - self.darken
        Draw.setColor(d, d, d, 1)
        Draw.draw(tex, HEAD_X, HEAD_Y, 0, 2, 2)
    end

    -- green splat where the shot landed
    if self.blob then
        local f = math.min(3, math.floor(self.blob.t / 0.1) + 1)
        Draw.setColor(1, 1, 1, math.min(1, (1.0 - self.blob.t) * 3))
        Draw.draw(Assets.getTexture("finale/blob_" .. f), 300, 230, 0, 2, 2, 18, 15)
    end

    -- "SOUL" in green under the head as the lyric ends
    if self.soul_text > 0 then
        love.graphics.setFont(Assets.getFont("main_mono", 32))
        Draw.setColor(0.3, 0.6, 0.2, math.min(1, self.soul_text / 0.4))
        love.graphics.print("sOUL", 286, 330)
    end

    -- SLAM! / POW! / KA-BLAM!
    for _, tx in ipairs(self.texts) do
        local a = math.min(1, (1.2 - tx.t) * 3)
        Draw.setColor(1, 1, 1, a)
        if tx.ka then
            Draw.draw(Assets.getTexture("finale/fx_ka"), 210, 150, -0.2, 2.5, 2.5)
            Draw.draw(Assets.getTexture("finale/fx_blam"), 330, 140, 0.15, 2.5, 2.5)
        else
            Draw.draw(Assets.getTexture(tx.tex), tx.x, tx.y, 0, 2, 2)
        end
    end

    -- VB rises from below at the very end
    if self.vb_y then
        Draw.setColor(1, 1, 1, 1)
        Draw.draw(Assets.getTexture("finale/vb_face"), 320, self.vb_y, 0, 2, 2, 115, 78)
    end
    if self.white > 0 then
        Draw.setColor(1, 1, 1, self.white)
        love.graphics.rectangle("fill", 0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
    end
    Draw.setColor(1, 1, 1, 1)
    super.draw(self)
end

return FinaleHead
