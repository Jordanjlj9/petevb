-- Distract turn 2 attack, "Onwards my steed! Let's reach new horizons!" (fight video ~7:10-7:28).
-- Shield SOUL (half arc) in a box on the left. A giant marionette horse jumps in on green strings,
-- bucks around on the right and spits clusters of white pellets and green orbs at the box.
local Horse, super = Class(Wave)

--- The party fades out while this attack's box is up (as in the video).
local function showParty(show)
    for _, b in ipairs(Game.battle.party) do
        b:fadeTo(show and 1 or 0, 0.2)
    end
end

function Horse:init()
    super.init(self)
    self.time = 17
    self:setArenaSize(136, 136)
    self:setArenaPosition(152, 188)
end

function Horse:onStart()
    showParty(false)
    local arena = Game.battle.arena
    local cx, cy = arena:getCenter()
    Game.battle:addChild(ArenaSpin(cx, cy, 136))
    Game.battle:swapSoul(ShieldSoul(cx, cy, true))
    Game.battle.soul:setPosition(cx, cy)
    Game.battle.soul.target_angle = 0

    local pete = Game.battle.encounter.pete
    pete:setAnimation("dark")
    pete:fadeTo(0, 0.4)

    local horse = PuppetHorse(560, -120)
    Game.battle:addChild(horse)
    self.horse = horse

    self.timer:script(function(wait)
        -- leap in from the top right
        horse:slideTo(430, 300, 0.6, "out-quad")
        wait(0.8)
        local spots = { { 460, 230 }, { 420, 330 }, { 470, 170 }, { 430, 280 }, { 450, 200 }, { 410, 320 }, { 460, 250 } }
        for n, spot in ipairs(spots) do
            -- hop
            horse:slideTo(spot[1], spot[2] - 40, 0.25, "out-quad")
            wait(0.25)
            horse:slideTo(spot[1], spot[2], 0.2, "in-quad")
            wait(0.25)
            -- spit
            horse:setMouth(true)
            local mx, my = horse.x - 120, horse.y - 90
            local dir = MathUtils.angle(mx, my, cx, cy)
            Assets.playSound("bigcut", 0.5)
            local kind = (n % 3 == 0) and "orb" or "pellet"
            if kind == "orb" then
                self:spawnBullet("pete_spit", mx, my, dir, 6, "orb")
            else
                for i = -1, 1 do
                    self:spawnBullet("pete_spit", mx, my, dir + i * 0.12, 6.5 + math.abs(i), "pellet")
                end
            end
            wait(0.3)
            horse:setMouth(false)
            wait(0.9)
        end
        -- gallops off
        horse:slideTo(SCREEN_WIDTH + 200, horse.y - 80, 0.7, "in-quad")
    end)
end

function Horse:onEnd()
    showParty(true)
    if self.horse then self.horse:remove() end
    local arena = Game.battle.arena
    if arena then
        local cx, cy = arena:getCenter()
        Game.battle:addChild(ArenaSpin(cx, cy, 136, true))
    end
    local pete = Game.battle.encounter.pete
    if pete then
        pete.alpha = 1
        pete:setAnimation("idle")
    end
end

return Horse
