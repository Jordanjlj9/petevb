-- Pete's giant head from the finale (part 4, 143.5-172.5) plus the revolvers floating at the
-- sides, the "SOUL" title, the hit effects (SLAM! / POW! / KA-BLAM!: the revolvers fire and spit
-- out their empty shells, the screen dims) and the giant bandaged bullet that comes down tip first
-- at the end (sheet cell 679, r4 169.75-172.75). The head plays the sheet's frames (finale/head_1..106) the way the recording does:
--   intro 6-74, letters 80-89 (loop), shots 35,36,37,39,18,19,26,27,28 (loop), hurt 102-106.
---@class FinaleHead : Object
local FinaleHead, super = Class(Object)

local HEAD_X, HEAD_Y = 212, 56 -- top-left of the head (sheet frame at 2x)

local SEQS = {
    intro = { frames = {}, speed = 1 / 14, loop = false },
    letters = { frames = { 80, 81, 82, 83, 84, 85, 86, 87, 88, 89 }, speed = 0.1, loop = true },
    shots = { frames = { 35, 36, 37, 39, 18, 19, 26, 27, 28 }, speed = 0.1, loop = true },
    hurt = { frames = { 102, 103, 104, 105, 106 }, speed = 0.1, loop = false },
    -- (full video 713.57-713.9) after a hit his head pops back up from below (its top first, eyes
    -- peering over the bottom), rises, then he's straight back into the letters
    reenter = { frames = { 39, 39, 18, 26 }, speed = 1 / 12, loop = false },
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
    self.aim = 0
    self.gun_t = 0
    self.texts = {}
    self.soul_text = 0
    self.blob = nil
    self.bullet_y = nil
    self.bullet_splat = nil
    self.darken = 0
    self.hit_dim = 0
    self.gun_alpha = 1
    self.white = 0
    self.ejects = {}
    self.fire_t = nil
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

-- one revolver each side: lying at the edge of the screen (144-148), then at "DRAW!" (148.25)
-- they swing up and in, aiming up past his head
local GUN_SPOTS = { { 20, 250 }, { 620, 250 } }
local GUN_AIM = { { 62, 265 }, { 578, 265 } }

function FinaleHead:hit(n)
    self:play("hurt")
    local names = { "finale/fx_slam", "finale/fx_pow", "finale/fx_blam" }
    -- the word lands on his face, swells and goes grey (153.67-154.1)
    table.insert(self.texts, { tex = names[math.min(n, 3)], t = 0, ka = n >= 3 })
    -- the revolvers fire and throw out their empty shells (153.67-154.0)
    self.fire_t = 0
    for i = 1, #GUN_AIM do
        local s = GUN_AIM[i]
        local dir = s[1] < 320 and 1 or -1
        table.insert(self.ejects, { x = s[1] + dir * 40, y = s[2] - 130, vx = dir * 340, vy = -900, t = 0, r = dir * 0.3 })
    end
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
    -- the screen dims for a moment after a hit (153.8-154.25)
    if self.fire_t then
        self.fire_t = self.fire_t + DT
        local f = self.fire_t
        if f < 0.05 then self.hit_dim = 0
        elseif f < 0.1 then self.hit_dim = (f - 0.05) / 0.05 * 0.6
        elseif f < 0.55 then self.hit_dim = 0.6
        elseif f < 0.65 then self.hit_dim = 0.6 * (1 - (f - 0.55) / 0.1)
        else self.hit_dim = 0; self.fire_t = nil end
    end
    for i = #self.ejects, 1, -1 do
        local e = self.ejects[i]
        e.t = e.t + DT
        e.vy = e.vy + 900 * DT
        e.x = e.x + e.vx * DT
        e.y = e.y + e.vy * DT
        if e.t > 0.6 then table.remove(self.ejects, i) end
    end
end

function FinaleHead:draw()
    -- revolvers at the sides, bobbing (they kick up when they fire)
    local gun = Assets.getTexture("finale/revolver")
    local kick = (self.fire_t and self.fire_t < 0.3) and (1 - self.fire_t / 0.3) * 0.4 or 0
    local k = self.aim
    for i = 1, #GUN_SPOTS do
        local s, d = GUN_SPOTS[i], GUN_AIM[i]
        local bob = math.sin(self.gun_t * 3 + i) * 3 * (1 - k)
        local flip = s[1] > 320 and -1 or 1
        local x = s[1] + (d[1] - s[1]) * k
        local y = s[2] + (d[2] - s[2]) * k + bob
        local rot = (-0.45 * k - kick) * flip
        local sc = 0.8 - 0.05 * k
        Draw.setColor(1, 1, 1, self.gun_alpha)
        Draw.draw(gun, x, y, rot, sc * flip, sc, 50, 44)
        -- the shot: a white streak of smoke from the muzzle
        if self.fire_t and self.fire_t < 0.35 then
            local a = 1 - self.fire_t / 0.35
            Draw.setColor(1, 1, 1, a * self.gun_alpha)
            local mx, my = x + flip * 30, y - 42
            love.graphics.setLineWidth(2)
            love.graphics.line(mx, my, mx + flip * (40 + self.fire_t * 140), my - 8)
            love.graphics.setLineWidth(1)
        end
    end
    -- the empty shells they throw out, three at a time
    local shell = Assets.getTexture("bullets/small_shot")
    for _, e in ipairs(self.ejects) do
        Draw.setColor(1, 1, 1, math.min(1, (0.6 - e.t) * 4))
        for k = -1, 1 do
            Draw.draw(shell, e.x + k * 11, e.y + math.abs(k) * 3, e.r, 2, 2, 6, 9)
        end
    end

    -- the head
    if not self.hide_head then
        local tex = Assets.getTexture("finale/head_" .. self:getFrame())
        local d = (1 - self.darken) * (1 - self.hit_dim)
        Draw.setColor(d, d, d, 1)
        Draw.draw(tex, HEAD_X, HEAD_Y, 0, 2, 2)
    end

    -- green splat where the shot landed
    if self.blob then
        local f = math.min(3, math.floor(self.blob.t / 0.1) + 1)
        Draw.setColor(1, 1, 1, math.min(1, (1.0 - self.blob.t) * 3))
        Draw.draw(Assets.getTexture("finale/blob_" .. f), 300, 230, 0, 2, 2, 18, 15)
    end

    -- "sOUL" finishes his last line where the captions were (r4 143.4-144.45): tall red letters,
    -- that flick to olive (143.95) and then sink, swell and go dark red before they vanish
    if self.soul_text > 0 then
        local e = 1.05 - self.soul_text
        local font = Assets.getFont("main_mono", 32)
        love.graphics.setFont(font)
        local sc, dy = 1.25, 0
        if e < 0.55 then
            Draw.setColor(0.8, 0.17, 0.17, 1)
        elseif e < 0.75 then
            Draw.setColor(0.42, 0.38, 0.08, 1)
        else
            Draw.setColor(0.32, 0.05, 0.05, 1)
            sc, dy = 1.45, 14
        end
        local w = font:getWidth("sOUL")
        love.graphics.print("sOUL", 320, 452 + dy, 0, sc, sc, w / 2, font:getHeight() / 2)
    end

    -- SLAM! / POW! / KA-BLAM!: lands on his face at 2x, swells and fades to grey
    for _, tx in ipairs(self.texts) do
        local t = tx.t
        local grow = 2 + math.min(1, math.max(0, (t - 0.05) / 0.15)) * 1.6
        local grey = 1 - math.min(1, math.max(0, (t - 0.05) / 0.15)) * 0.55
        local a = math.min(1, math.max(0, (0.42 - t) / 0.15))
        Draw.setColor(grey, grey, grey, a)
        if tx.ka then
            local ka, bl = Assets.getTexture("finale/fx_ka"), Assets.getTexture("finale/fx_blam")
            Draw.draw(ka, 180, 225, -0.25, grow * 0.9, grow * 0.9, ka:getWidth() / 2, ka:getHeight() / 2)
            Draw.draw(bl, 405, 270, 0.3, grow * 0.9, grow * 0.9, bl:getWidth() / 2, bl:getHeight() / 2)
        else
            local tex = Assets.getTexture(tx.tex)
            Draw.draw(tex, 342, 140, -0.35, grow, grow, tex:getWidth() / 2, tex:getHeight() / 2)
        end
    end

    -- the giant bandaged bullet, tip first, coming down over his head (169.75-172.75)
    if self.bullet_y then
        local tex = Assets.getTexture("finale/vb_face")
        if self.bullet_splat then
            -- (172.8) it squashes into a white blob that grows over the whole screen
            local k = self.bullet_splat
            Draw.setColor(0.13, 0.13, 0.13, k)
            love.graphics.rectangle("fill", 0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
            Draw.setColor(1, 1, 1, 1)
            love.graphics.rectangle("fill", 176, 0, 288, 210 + k * 100)
            love.graphics.ellipse("fill", 322, 300, 208 + k * 420, 108 + k * 380)
        else
            Draw.setColor(1, 1, 1, 1)
            Draw.draw(tex, 320, self.bullet_y, math.pi / 2, 2, 2, tex:getWidth(), tex:getHeight() / 2)
        end
    end
    if self.white > 0 then
        Draw.setColor(1, 1, 1, self.white)
        love.graphics.rectangle("fill", 0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
    end
    Draw.setColor(1, 1, 1, 1)
    super.draw(self)
end

return FinaleHead
