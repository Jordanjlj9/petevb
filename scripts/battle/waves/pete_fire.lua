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

function Fire:init()
    super.init(self)
    self.time = 8.6
    self:setArenaSize(140, 140)
    self:setArenaPosition(CX, CY)
end

function Fire:onStart()
    Game.battle:addChild(ArenaSpin(CX, CY, 140))
    Game.battle:swapSoul(ShieldSoul(CX, CY))
    Game.battle.soul:setPosition(CX, CY)
    local pete = Game.battle.encounter.pete
    pete:setAnimation("dark")
    self.pete = pete
    -- the pink "BLAM!" over the party as he fires
    Game.battle:addChild(PopText("BLAM!", 150, 70, { 1, 0.45, 0.75 }, 28, 0.9, -0.3))
    Assets.playSound("bigcut")

    for _, ev in ipairs(SCRIPT) do
        self.timer:after(ev[1], function()
            if ev[2] == "shot" then
                PeteFireAt(self, CX, CY, ev[3], 16)
            elseif ev[2] == "gold" then
                self:spawnBullet("pete_shot", SCREEN_WIDTH + 10, CY, math.pi, 17, "yellow", true)
            elseif ev[2] == "orbit" then
                self:spawnBullet("pete_orbit", CX, CY, ev[3], ev[4], ev[5], 150, 140)
            elseif ev[2] == "green" then
                local g = self:spawnBullet("pete_bigshot", SCREEN_WIDTH + 90, CY)
                g.physics.speed = 18
                g.physics.direction = math.pi
            end
        end)
    end
end

function Fire:onEnd()
    Game.battle:addChild(ArenaSpin(CX, CY, 140, true))
    if self.pete then self.pete:setAnimation("idle") end
end

return Fire
