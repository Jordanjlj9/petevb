-- Turn 9 attack, "Ready. Aim. FIRE!" (part 4, 67.5-76.2). Green SOUL + shield in a 140x140 box.
-- Shots come in from every side (light blue far off, red up close), gold cartridges circle the
-- box and dive in from the side, and it ends with the big green shell from the right.
-- Every time below is when the shot first shows up on screen in the recording, measured from
-- the moment the box finished spinning in (67.6).
local Fire, super = Class(Wave)

local CX, CY = 321, 189
local R, TR, T, TL, L, BL, B, BR = 0, -math.pi / 4, -math.pi / 2, -3 * math.pi / 4, math.pi, 3 * math.pi / 4, math.pi / 2, math.pi / 4

local SCRIPT = {
    { 1.65, "shot", R }, { 1.78, "shot", R }, { 1.9, "shot", R }, { 1.95, "gold", R },
    { 2.4, "orbit", -1.08, math.pi, -3.6 },
    { 3.1, "shot", TR }, { 3.4, "shot", T },
    { 3.6, "orbit", -2.36, math.pi / 4, -3.2 },
    { 4.6, "shot", BR }, { 4.9, "shot", B }, { 5.1, "shot", BL }, { 5.2, "shot", TR },
    { 5.6, "shot", T }, { 5.7, "shot", TL }, { 6.1, "shot", B }, { 6.3, "shot", T },
    { 6.4, "shot", R }, { 6.6, "shot", L },
    { 6.9, "green" },
}

-- Opening and ending measured at 10 fps (recording times; the bubble closes at 67.4):
--   67.4 Pete aims at the SOUL as the box spins in; 67.7 BLAM!!! (shells fly up out of the top);
--   67.9 he slides off to the right and the party fades out; 68.6 a sign swings in on the right and
--   the first shot from the right bursts through it; 74.45 the big green shell (at the shield by
--   74.85); 76.1 Pete and the party come back; 76.4 the box spins away.
local T0 = 67.4
local SCRIPT_T0 = 67.6

local function showParty(show)
    for _, b in ipairs(Game.battle.party) do
        b:fadeTo(show and 1 or 0, 0.2)
    end
end

function Fire:init()
    super.init(self)
    self.time = (76.65 - T0) - 0.5
    self:setArenaSize(140, 140)
    self:setArenaPosition(CX, CY)
end

function Fire:onStart()
    Game.battle:swapSoul(ShieldSoul(CX, CY))
    Game.battle.soul:setPosition(CX, CY)
end

function Fire:onArenaEnter()
    local battle = Game.battle
    local spin = ArenaSpin(CX, CY, 140)
    spin.duration = 0.6
    battle:addChild(spin)
    local pete = battle.encounter.pete
    self.pete = pete
    self.pete_home = pete and { pete.x, pete.y }
    if pete then pete:setAnimation("dark_aimshot") end

    self.timer:after(67.7 - T0, function()
        Assets.playSound("bigcut")
        battle:addChild(PopText("BLAM!!!", CX + 30, CY - 20, { 0.75, 0.75, 0.75 }, 16, 0.6, 0.35))
        if pete then
            pete:setAnimation("dark_blam")
            self:ejectShells(pete.x - 40, pete.y - 120)
        end
    end)
    self.timer:after(67.9 - T0, function()
        if pete then
            pete:slideTo(pete.x + 300, pete.y, 0.17, "in-quad")
            self.timer:after(0.2, function() pete.visible = false end)
        end
        showParty(false)
    end)
    self.timer:after(68.6 - T0, function() self:signIn() end)
    self.timer:after(76.1 - T0, function()
        showParty(true)
        if pete and self.pete_home then
            pete.physics.move_target = nil
            pete:setPosition(self.pete_home[1], self.pete_home[2])
            pete.visible = true
            pete.alpha = 0
            pete:fadeTo(1, 0.2)
            pete:setAnimation("dark")
        end
    end)

    local first_right = true
    for _, ev in ipairs(self:script()) do
        local at = ev[1] + SCRIPT_T0 - T0
        if ev[2] == "green" then at = 74.45 - T0 end
        self.timer:after(at, function()
            if ev[2] == "shot" then
                PeteFireAt(self, CX, CY, ev[3], ev[4] or 16)
                if ev[3] == R and first_right then
                    first_right = false
                    self.timer:after(0.1, function() self:signBreak() end)
                end
            elseif ev[2] == "gold" then
                self:spawnBullet("pete_shot", SCREEN_WIDTH + 10, CY, math.pi, 17, "yellow", true)
            elseif ev[2] == "orbit" then
                self:spawnBullet("pete_orbit", CX, CY, ev[3], ev[4], ev[5], 150, 140)
            elseif ev[2] == "green" then
                local from = ev[3] or R
                local g = self:spawnBullet("pete_bigshot", CX + math.cos(from) * 360, CY + math.sin(from) * 300)
                g.physics.speed = 22
                g.physics.direction = from + math.pi
                g.rotation = from
            end
        end)
    end
    return true
end

--- The shots for this visit. The first time it's the recording's. When the attack comes round
--- again it's a new volley every time (not the old one turned round): shots in bursts from one
--- side, crossfire from opposite sides, or sweeping round the box; one to three gold cartridges
--- circling either way and diving in from wherever; and the big green shell from any side.
--- Angrier Pete (see PeteHeat): more shots, quicker.
function Fire:script()
    local round = PeteRound()
    if round == 0 then return SCRIPT end
    local rng = PeteRandom()
    local heat = PeteHeat()
    local speed = math.min(21, 16 + round + heat)
    local out = {}
    local function side() return (rng:random(0, 7)) * math.pi / 4 end
    local t = 1.65
    -- the opening shot from the right still bursts through the sign
    table.insert(out, { t, "shot", R, speed })
    t = t + 0.35
    local last_gold = -10
    while t < 6.6 do
        local kind = rng:random(1, 4)
        if kind == 1 then
            -- a burst of 2-4 from one side
            local a = side()
            for i = 0, rng:random(1, 3) do table.insert(out, { t + i * 0.12, "shot", a, speed }) end
            t = t + 0.75
        elseif kind == 2 then
            -- crossfire: one side, then straight across
            local a = side()
            table.insert(out, { t, "shot", a, speed })
            table.insert(out, { t + 0.25, "shot", a + math.pi, speed })
            t = t + 0.7
        elseif kind == 3 then
            -- a sweep round the box, an eighth at a time, either way
            local a, step = side(), (rng:random() < 0.5 and 1 or -1) * math.pi / 4
            for i = 0, 3 do table.insert(out, { t + i * 0.16, "shot", a + step * i, speed }) end
            t = t + 0.9
        elseif t - last_gold > 1.2 then
            -- a gold cartridge circling the box, diving in somewhere else
            local a0 = rng:random() * math.pi * 2
            local dir = rng:random() < 0.5 and -1 or 1
            local a1 = a0 + dir * (math.pi * (0.6 + rng:random() * 0.9))
            table.insert(out, { t, "orbit", a0, a1, dir * (3.0 + rng:random() * 0.8) })
            last_gold = t
            t = t + 0.5
        end
        t = t - heat * 0.08
    end
    table.insert(out, { 6.9, "green", side() })
    table.sort(out, function(a, b) return a[1] < b[1] end)
    return out
end

--- The six shells from his gun fly up and out of the top of the screen.
function Fire:ejectShells(x, y)
    for i = 1, 6 do
        local shell = Sprite(i % 2 == 0 and "bullets/pete_bullet" or "bullets/pete_bullet_blue", x + i * 9, y - i * 3)
        shell:setOrigin(0.5, 0.5)
        shell:setScale(2)
        shell.rotation = -math.pi / 2 + 0.3
        shell.layer = BATTLE_LAYERS["above_bullets"]
        shell.physics.speed_x = 3 + i * 0.6
        shell.physics.speed_y = -14 - i * 0.5
        shell.graphics.spin = 0.12
        Game.battle:addChild(shell)
        self.timer:after(0.6, function() shell:remove() end)
    end
end

--- The sign on its bar swings in from the right edge and hangs there (2x, top left at 524, 126).
function Fire:signIn()
    Assets.playSound("swallow")
    local sign = Sprite("battle/sign", SCREEN_WIDTH + 20, 126)
    sign:setScale(2)
    sign:setFrame(1)
    sign.rotation = -0.5
    sign.layer = BATTLE_LAYERS["above_arena"]
    Game.battle:addChild(sign)
    self.timer:tween(0.1, sign, { x = 524, rotation = 0 }, "out-quad")
    self.timer:after(0.1, function() sign:play(0.08, false) end)
    self.sign = sign
end

--- The first shot from the right bursts out through the sign: like in turn 1 it's knocked up and
--- off the top right corner, spinning, leaving a few grey bits drifting in the air.
function Fire:signBreak()
    local sign = self.sign
    if not sign or sign:isRemoved() then return end
    Assets.playSound("break2")
    sign.physics.speed_x = 32
    sign.physics.speed_y = -40
    sign.graphics.spin = -0.5
    self.timer:after(0.25, function() sign:remove() end)
    for i = 1, 3 do
        local bit = Sprite("battle/sign_bit_" .. i, sign.x + MathUtils.random(-80, 20), sign.y + MathUtils.random(-40, 10))
        bit:setScale(2)
        bit:setColor(0.6, 0.6, 0.6)
        bit.layer = BATTLE_LAYERS["above_arena"]
        bit.physics.speed_x = MathUtils.random(-1, 1)
        bit.physics.speed_y = MathUtils.random(-1.5, 0.5)
        bit.physics.gravity = 0.05
        Game.battle:addChild(bit)
        self.timer:after(0.15, function() bit:fadeOutAndRemove(0.15) end)
    end
end

function Fire:onEnd()
    showParty(true)
    if self.sign and not self.sign:isRemoved() then self.sign:remove() end
    Game.battle:addChild(ArenaSpin(CX, CY, 140, true))
    local pete = self.pete
    if pete then
        pete.physics.move_target = nil
        if self.pete_home then pete:setPosition(self.pete_home[1], self.pete_home[2]) end
        pete.visible = true
        pete.alpha = 1
        pete:setAnimation("idle")
    end
end

return Fire
