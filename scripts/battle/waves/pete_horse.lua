-- Distract-turn attack "Onwards my steed! Let's reach new horizons!" Rebuilt from the recording
-- (part 3, 69.9-88.1) at 15 fps. Times below are seconds after Pete's bubble closes (69.93).
--   0.0   the box spins in in the middle (140 px); 0.6 the party fades out; 1.0 the SOUL turns
--         green and gets the half shield
--   1.74  the box slides over to the left (centre x 152) while the marionette horse leaps in from
--         the top right over Pete (who vanishes)
--   0.45  Pete turns, crouches and whistles for it (frame-matched); 1.72 he leaps up onto it
--   2.3-16  it bobs up and down on its strings on the right, galloping in the air. From 4.7 to
--         9.8 its jaw hangs open and it spits a steady stream of pellets, three at a time (see
--         pete_spit); at 7.04 the green apple comes out, bounces off the SOUL twice and the third
--         time flies back into the horse (9.47), which gets more torn up and spits nothing for a
--         while; from 12.4 to 16.1 the stream again
--   16.1  it springs off the top right; 17.6 Pete and the party come back; 18.1 the box spins away
local Horse, super = Class(Wave)

local CX0, CX1, CY = 321, 152.5, 188.5
local SIZE = 140
local T0 = 69.93
local function at(t) return t - T0 end

-- horse body centre over time (recording time, x, y)
local PATH = {
    { 71.73, 640, -60 }, { 72.2, 463, 250 }, { 72.9, 470, 185 }, { 73.6, 492, 135 }, { 74.0, 494, 140 },
    { 74.8, 515, 213 }, { 75.4, 498, 170 }, { 76.1, 470, 100 }, { 76.6, 455, 138 }, { 77.0, 440, 160 },
    { 77.3, 440, 230 }, { 77.7, 445, 175 }, { 78.0, 450, 132 }, { 78.5, 458, 122 }, { 79.0, 460, 126 },
    { 79.3, 465, 145 }, { 79.6, 548, 121 }, { 80.0, 545, 124 }, { 80.4, 495, 146 }, { 80.7, 485, 153 },
    { 81.2, 474, 184 }, { 81.7, 465, 216 }, { 82.2, 460, 190 }, { 82.7, 452, 120 }, { 83.1, 452, 97 },
    { 83.6, 452, 107 }, { 84.0, 452, 135 }, { 84.7, 452, 215 }, { 85.2, 456, 155 }, { 85.7, 466, 121 },
    { 86.0, 530, 138 }, { 86.4, 720, -40 },
}
-- when its jaw hangs open and the pellets stream out (recording time), a cluster every ~0.3 s
local STREAMS = { { 74.6, 79.75 }, { 82.3, 86.0 } }
local CLUSTER_GAP = 0.3
-- the apple
local APPLES = { 76.97 }

local function showParty(show)
    for _, b in ipairs(Game.battle.party) do
        b:fadeTo(show and 1 or 0, 0.2)
    end
end

function Horse:init()
    super.init(self)
    self.time = at(88.1) - 0.5
    self:setArenaSize(SIZE - 8, SIZE - 8)
    self:setArenaPosition(CX0, CY)
end

function Horse:onArenaEnter()
    local battle = Game.battle
    local spin = ArenaSpin(CX0, CY, SIZE)
    spin.duration = 0.6
    battle:addChild(spin)
    self.clock = 0
    local pete = battle.encounter.pete
    self.pete = pete
    if pete then pete:setAnimation("dark") end

    -- 0.45 he turns, crouches and whistles for his horse (70.38-71.32)
    self.timer:after(at(70.383), function()
        if pete then pete:setAnimation("dark_whistle") end
    end)
    -- (0.85 the party fades out; the SOUL's already green with its shield at 0.8)
    self.timer:after(0.85, function() showParty(false) end)
    self.timer:after(0.7, function()
        local arena = battle.arena
        local cx, cy = arena and arena:getCenter() or CX0, CY
        battle:swapSoul(ShieldSoul(cx, cy, true))
        battle.soul:setPosition(cx, cy)
        battle.soul.target_angle = 0
    end)
    -- 1.74 the box slides left and the horse leaps in over Pete
    self.timer:after(at(71.67), function()
        local arena = battle.arena
        if arena then
            local st = { x = CX0 }
            self.timer:tween(0.47, st, { x = CX1 }, "out-quad")
            self.timer:during(0.49, function()
                local dx = st.x - arena.x
                arena:setPosition(st.x, CY)
                if battle.soul then battle.soul.x = battle.soul.x + dx end
            end)
        end
        if pete then
            -- he leaps up and to the right onto it (71.65: +14,-6 native px a frame) and is gone,
            -- leaving a few fading afterimages behind under the horse
            Assets.playSound("jump")
            pete:setAnimation("dark_leap")
            local hx, hy = pete.x, pete.y
            self.timer:after(1 / 30, function()
                pete.x, pete.y = hx + 28, hy - 12
            end)
            self.timer:after(2 / 30, function()
                local tex = pete.sprite.texture
                local off = pete.sprite:getOffset()
                local ox, oy = off[1], off[2]
                for i = 0, 2 do
                    local ghost = Sprite(tex, 0, 0)
                    ghost:setScale(2)
                    ghost.x = pete.x - pete.width + (ox + 14 * i) * 2
                    ghost.y = pete.y - pete.height * 2 + (oy - 6 * i) * 2
                    ghost.alpha = 0.45 - 0.1 * i
                    ghost.layer = pete.layer
                    battle:addChild(ghost)
                    ghost:fadeOutAndRemove(0.25 + 0.05 * i)
                end
                pete.visible = false
                pete.x, pete.y = hx, hy
                pete:setAnimation("dark")
            end)
        end
        local horse = PuppetHorse(PATH[1][2], PATH[1][3])
        battle:addChild(horse)
        self.horse = horse
    end)
    self:schedule()
    -- 17.6 Pete and the party come back
    self.timer:after(at(87.53), function()
        showParty(true)
        if pete then
            pete.visible = true
            pete.alpha = 0
            pete:fadeTo(1, 0.2)
        end
    end)
    return true
end

function Horse:onStart() end

--- Plan the spitting. The first time it's the recording's; when the attack comes round again it's
--- new every time: the streams start and stop at other moments (sometimes in tighter bursts), the
--- clusters come in different shapes, and there can be more than one apple.
function Horse:schedule()
    local round = PeteRound()
    local streams, apples, gap = STREAMS, APPLES, CLUSTER_GAP
    self.shape = "three"
    if round > 0 then
        local rng = PeteRandom()
        self.rng = rng
        streams, apples = {}, {}
        local t = 73.6 + rng:random() * 1.4
        while t < 85.0 do
            local len = 1.2 + rng:random() * 2.6
            table.insert(streams, { t, math.min(86.0, t + len) })
            t = t + len + 0.8 + rng:random() * 1.6
        end
        local n = rng:random(1, 2) + (PeteHeat() > 0 and 1 or 0)
        local slots = { 75.5, 77.5, 80.0, 82.5 }
        for i = 1, n do table.insert(apples, table.remove(slots, rng:random(1, #slots))) end
        gap = 0.22 + rng:random() * 0.14
        self.shape = ({ "three", "line", "five", "pairs" })[rng:random(1, 4)]
    end
    self.gap = gap * (PeteHeat() > 0 and 0.8 or 1)
    self.streams = streams
    for _, st in ipairs(streams) do
        self.timer:after(at(st[1]) - 0.12, function() if self.horse then self.horse:setMouth(true) end end)
        self.timer:after(at(st[2]), function()
            if self.horse and not self:streaming(T0 + self.clock + 0.05) then self.horse:setMouth(false) end
        end)
    end
    for _, t in ipairs(apples) do
        self.timer:after(at(t), function() self:spitApple() end)
    end
end

--- Whether the jaw is open and pellets are streaming at recording time `rec`.
function Horse:streaming(rec)
    for _, st in ipairs(self.streams or {}) do
        if rec >= st[1] and rec < st[2] then return true end
    end
    return false
end

--- Where a cluster flies out to before it comes at the SOUL (video F 432.3-441.2, ball by ball):
--- just off the box's bottom right corner when the jaw is low (they drop out down and left), off
--- its top right corner when the jaw is up (up and left).
function Horse:spitTarget(mx, my)
    local function r() return (self.rng and self.rng:random() or love.math.random()) - 0.5 end
    local soul = Game.battle.soul
    local sx, sy = CX1, CY
    if soul then sx, sy = soul.x, soul.y end
    if my < sy - 23 then
        return sx + 150 + r() * 16, sy - 100 + r() * 36
    end
    return sx + 138 + r() * 50, sy + 80 + r() * 24
end

--- One cluster of pellets out of the open jaw.
function Horse:spitCluster()
    local horse = self.horse
    if not horse or horse:isRemoved() then return end
    local mx, my = horse:getMouth()
    local tx, ty = self:spitTarget(mx, my)
    local dir = math.pi
    local heat = PeteHeat()
    -- (out to the spot and a moment's pause, then they speed up towards the SOUL: ~380 px/s per
    -- second up to ~320 px/s, barely turning once they're off)
    local accel, top = 380 + heat * 60, 320 + heat * 60
    -- (video F 432.6-433.5: three small balls in a little triangle, travelling together)
    local offs = { { 0, 0 }, { 14, -5 }, { 5, 11 } }
    if self.shape == "line" then offs = { { 0, 0 }, { 13, 3 }, { 26, 6 } }
    elseif self.shape == "five" then offs = { { 0, 0 }, { 12, -4 }, { 4, 9 }, { -8, 4 }, { 16, 8 } }
    elseif self.shape == "pairs" then offs = { { 0, 0 }, { 10, 6 } } end
    for _, o in ipairs(offs) do
        local opts = { hover = { tx + o[1], ty + o[2] }, speed = 0, accel = accel, max_speed = top, turn = 0.6 }
        local p = self:spawnBullet("pete_spit", mx + o[1], my + o[2], dir, "pellet", opts)
        p.layer = horse.layer + 0.01
    end
end

--- The green apple out of its jaw.
function Horse:spitApple()
    local horse = self.horse
    if not horse or horse:isRemoved() then return end
    horse:setMouth(true)
    local mx, my = horse:getMouth()
    local apple = self:spawnBullet("pete_spit", mx, my, 0, "apple")
    apple.layer = horse.layer + 0.01
    apple.horse = horse
    apple.on_hit = function()
        if horse:isRemoved() then return end
        horse:hurt()
        Assets.playSound("damage")
        Game.battle:shakeCamera(3)
        -- (79.4-82.3) it's too shaken to spit for a bit
        self.quiet_until = T0 + self.clock + 2.9
        horse:setMouth(false)
    end
    self.timer:after(0.4, function()
        if not self:streaming(T0 + self.clock) and not horse:isRemoved() then horse:setMouth(false) end
    end)
end

function Horse:pathAt(rec)
    if rec <= PATH[1][1] then return PATH[1][2], PATH[1][3] end
    for i = 1, #PATH - 1 do
        local a, b = PATH[i], PATH[i + 1]
        if rec <= b[1] then
            local k = (rec - a[1]) / (b[1] - a[1])
            k = k * k * (3 - 2 * k) -- ease between the measured points
            return a[2] + (b[2] - a[2]) * k, a[3] + (b[3] - a[3]) * k
        end
    end
    return PATH[#PATH][2], PATH[#PATH][3]
end

function Horse:update()
    super.update(self)
    self.clock = (self.clock or 0) + DT
    local horse = self.horse
    if horse and not horse:isRemoved() then
        horse.x, horse.y = self:pathAt(T0 + self.clock)
        -- the pellet stream
        local rec = T0 + self.clock
        if self:streaming(rec) and not (self.quiet_until and rec < self.quiet_until) then
            self.cluster_t = (self.cluster_t or self.gap) + DT
            if self.cluster_t >= self.gap then
                self.cluster_t = 0
                self:spitCluster()
            end
        else
            self.cluster_t = nil
        end
        if self.clock > at(86.4) then horse:remove() end
    end
end

function Horse:onEnd()
    showParty(true)
    if self.horse then self.horse:remove() end
    local arena = Game.battle.arena
    if arena then
        local cx, cy = arena:getCenter()
        Game.battle:addChild(ArenaSpin(cx, cy, SIZE, true))
    end
    local pete = self.pete
    if pete then
        pete.visible = true
        pete.alpha = 1
        pete:setAnimation("idle")
    end
end

return Horse
