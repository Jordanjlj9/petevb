-- Distract-turn attack "Onwards my steed! Let's reach new horizons!" Rebuilt from the recording
-- (part 3, 69.9-88.1) at 15 fps. Times below are seconds after Pete's bubble closes (69.93).
--   0.0   the box spins in in the middle (140 px); 0.6 the party fades out; 1.0 the SOUL turns
--         green and gets the half shield
--   1.74  the box slides over to the left (centre x 152) while the marionette horse leaps in from
--         the top right over Pete (who vanishes)
--   2.3-16  it bobs up and down on its strings on the right, galloping in the air, and every so
--         often its jaw drops and it spits white pellets (in threes) or a green orb at the box.
--         Green: let it hit the SOUL and it bounces back into the horse, which gets more torn up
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
-- spits: recording time, kind
local SPITS = {
    { 73.3, "pellet" }, { 74.95, "pellet" }, { 75.6, "pellet" }, { 76.85, "orb" }, { 77.55, "pellet" },
    { 78.4, "orb" }, { 79.35, "pellet" }, { 80.6, "pellet" }, { 81.6, "pellet" }, { 82.45, "pellet" },
    { 83.4, "pellet" }, { 84.2, "orb" }, { 85.0, "pellet" }, { 85.6, "pellet" },
}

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

    self.timer:after(0.6, function() showParty(false) end)
    self.timer:after(1.0, function()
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
            -- he blurs into afterimages and is gone
            for i = 1, 3 do
                local ghost = Sprite(pete.sprite.texture, pete.x, pete.y)
                ghost:setOrigin(0.5, 1)
                ghost:setScale(2)
                ghost.alpha = 0.5
                ghost.layer = pete.layer
                battle:addChild(ghost)
                ghost:slideTo(pete.x - 30 * i, pete.y - 40 * i, 0.3)
                ghost:fadeOutAndRemove(0.3)
            end
            pete.visible = false
        end
        local horse = PuppetHorse(PATH[1][2], PATH[1][3])
        battle:addChild(horse)
        self.horse = horse
    end)
    for _, s in ipairs(self:spits()) do
        self.timer:after(at(s[1]), function() self:spit(s[2]) end)
    end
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

-- When the attack comes round again the horse spits differently: wide fans of five and green orbs
-- at other moments, then quick strings of pellets, and it bobs high where it bobbed low.
local SPIT_VARIANTS = {
    { { 73.3, "fan" }, { 74.6, "orb" }, { 75.6, "pellet" }, { 76.5, "fan" }, { 77.55, "pellet" },
      { 78.4, "fan" }, { 79.35, "orb" }, { 80.2, "pellet" }, { 81.0, "fan" }, { 81.6, "pellet" },
      { 82.45, "orb" }, { 83.4, "fan" }, { 84.4, "pellet" }, { 85.2, "fan" } },
    { { 73.3, "stream" }, { 74.95, "orb" }, { 75.9, "stream" }, { 76.85, "pellet" }, { 77.7, "stream" },
      { 78.6, "orb" }, { 79.6, "stream" }, { 80.6, "fan" }, { 81.6, "stream" }, { 82.6, "orb" },
      { 83.4, "stream" }, { 84.3, "fan" }, { 85.1, "stream" } },
}

function Horse:spits()
    local round = PeteRound()
    self.flip = round % 2 == 1
    if round == 0 then return SPITS end
    return SPIT_VARIANTS[((round - 1) % #SPIT_VARIANTS) + 1]
end

function Horse:pathAt(rec)
    if rec <= PATH[1][1] then return PATH[1][2], PATH[1][3] end
    for i = 1, #PATH - 1 do
        local a, b = PATH[i], PATH[i + 1]
        if rec <= b[1] then
            local k = (rec - a[1]) / (b[1] - a[1])
            k = k * k * (3 - 2 * k) -- ease between the measured points
            -- (repeat visits: high where it was low and low where it was high, but it still leaps
            -- in from and off the top right the same way)
            local function py(j) return (self.flip and j > 1 and j < #PATH) and (340 - PATH[j][3]) or PATH[j][3] end
            local ya, yb = py(i), py(i + 1)
            return a[2] + (b[2] - a[2]) * k, ya + (yb - ya) * k
        end
    end
    return PATH[#PATH][2], PATH[#PATH][3]
end

--- Jaw drops, then a spray of three pellets or one green orb at the SOUL.
function Horse:spit(kind)
    local horse = self.horse
    if not horse or horse:isRemoved() then return end
    horse:setMouth(true)
    self.timer:after(0.12, function()
        local soul = Game.battle.soul
        local mx, my = horse:getMouth()
        local tx, ty = CX1, CY
        if soul then tx, ty = soul.x, soul.y end
        local dir = MathUtils.angle(mx, my, tx, ty)
        Assets.playSound("bigcut", 0.5)
        if kind == "orb" then
            local orb = self:spawnBullet("pete_spit", mx, my, dir, 7, "orb")
            orb.horse = horse
        elseif kind == "fan" then
            for i = -2, 2 do
                local p = self:spawnBullet("pete_spit", mx + i * 5, my + math.abs(i) * 6, dir + i * 0.16, 7.5 + math.abs(i) * 0.5, "pellet")
                p.alpha = 0.55
                p:fadeTo(1, 0.4)
            end
        elseif kind == "stream" then
            for i = 0, 4 do
                self.timer:after(i * 0.07, function()
                    local p = self:spawnBullet("pete_spit", mx, my, dir + (i - 2) * 0.03, 9, "pellet")
                    p.alpha = 0.55
                    p:fadeTo(1, 0.3)
                end)
            end
        else
            for i = -1, 1 do
                local p = self:spawnBullet("pete_spit", mx + i * 6, my + math.abs(i) * 8, dir + i * 0.1, 8 + math.abs(i) * 0.6, "pellet")
                p.alpha = 0.55
                p:fadeTo(1, 0.4)
            end
        end
    end)
    self.timer:after(0.45, function() horse:setMouth(false) end)
end

function Horse:update()
    super.update(self)
    self.clock = (self.clock or 0) + DT
    local horse = self.horse
    if horse and not horse:isRemoved() then
        horse.x, horse.y = self:pathAt(T0 + self.clock)
        -- a bounced green orb that reaches the horse tears it up a bit more
        for _, b in ipairs(self.bullets) do
            if b.kind == "orb" and b.reflected and not b.hit_horse
                and MathUtils.dist(b.x, b.y, horse.x - 40, horse.y - 10) < 90 then
                b.hit_horse = true
                horse:hurt()
                Assets.playSound("damage")
                Game.battle:shakeCamera(3)
                b:remove()
            end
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
