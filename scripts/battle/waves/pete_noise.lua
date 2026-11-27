-- Distract turn 3 attack, "Let's make some noise!" (fight video ~8:15-8:25).
-- Shield SOUL (full octagon) in the middle box; cartridges with green muzzle stars fly in from
-- all around. Turn the shield to block them.
local Noise, super = Class(Wave)

--- The party fades out while this attack's box is up (as in the video).
local function showParty(show)
    for _, b in ipairs(Game.battle.party) do
        b:fadeTo(show and 1 or 0, 0.2)
    end
end

local DIRS = { 0, math.pi, -math.pi / 2, math.pi / 2, -math.pi / 4, math.pi / 4, -3 * math.pi / 4, 3 * math.pi / 4 }

function Noise:init()
    super.init(self)
    self.time = 10.5
    self:setArenaSize(136, 136)
    self:setArenaPosition(325, 188)
end

function Noise:onStart()
    showParty(false)
    local arena = Game.battle.arena
    local cx, cy = arena:getCenter()
    Game.battle:addChild(ArenaSpin(cx, cy, 136))
    Game.battle:swapSoul(ShieldSoul(cx, cy))
    Game.battle.soul:setPosition(cx, cy)
    local pete = Game.battle.encounter.pete
    pete:setAnimation("dark")

    self.timer:script(function(wait)
        wait(0.6)
        local last
        for n = 1, 14 do
            local a
            repeat a = DIRS[MathUtils.randomInt(1, #DIRS + 1)] until a ~= last
            last = a
            local dist = 340
            Assets.playSound("bigcut", 0.6)
            self:spawnBullet("pete_cartridge", cx + math.cos(a) * dist, cy + math.sin(a) * dist, a + math.pi, 9, n % 4 == 0)
            wait(n < 6 and 0.75 or 0.55)
        end
    end)
end

function Noise:onEnd()
    showParty(true)
    local arena = Game.battle.arena
    if arena then
        local cx, cy = arena:getCenter()
        Game.battle:addChild(ArenaSpin(cx, cy, 136, true))
    end
    local pete = Game.battle.encounter.pete
    if pete then pete:setAnimation("idle") end
end

return Noise
