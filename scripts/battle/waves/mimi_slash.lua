-- Mimiquin, turn 1 (weird route video 68.8-77.4): it steps back, turns into its copy of Kris and
-- swings: big white triple crescents fly in from the right across the box, some of them tilted.
-- (The box is the video's: 182x178 around 319,187.)
local Wave, super = Class(Wave)

function Wave:init()
    super.init(self)
    self.time = 8.4
    self:setArenaSize(182, 178)
    self:setArenaPosition(319, 187)
end

function Wave:onStart()
    local mimi = Game.battle.encounter.mimi
    self.mimi = mimi
    -- (68.9-69.7) it hops back to the right and flashes into the copy
    self.timer:tween(0.3, mimi, { x = mimi.x + 76 }, "out-quad")
    self.timer:after(0.45, function()
        mimi:flash()
        mimi:setForm("dopple")
    end)
    -- (70.1-77.0) the slashes: ~one every 0.6 s, at random heights, a few tilted
    local t = 1.25
    for i = 1, 11 do
        self.timer:after(t, function() self:slash(i) end)
        t = t + 0.5 + MathUtils.random(0, 0.25)
    end
end

function Wave:slash(i)
    local arena = Game.battle.arena
    local ax, ay = arena:getCenter()
    local y = ay + MathUtils.random(-80, 80)
    local tilt = (i % 3 == 0) and MathUtils.random(-0.45, 0.45) or MathUtils.random(-0.12, 0.12)
    local b = self:spawnBullet("mimi_slashb", ax + 170, y, math.pi + tilt)
    Assets.playSound("laz_c", 0.6)
end

function Wave:onEnd()
    if self.mimi then
        self.mimi.x = Game.battle.encounter.mimi_home_x or self.mimi.x - 76
    end
end

return Wave
