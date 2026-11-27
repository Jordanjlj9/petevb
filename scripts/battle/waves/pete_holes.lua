-- Turn 3 attack, "Let's put some holes into ya!" (fight video ~1:36-1:46).
-- Little riders gallop across the screen while a crosshair hunts the SOUL and fires.
local Holes, super = Class(Wave)

function Holes:init()
    super.init(self)
    self.time = 10
    self:setArenaSize(142, 112)
end

function Holes:onStart()
    local arena = Game.battle.arena
    local cx, cy = arena:getCenter()
    Game.battle:addChild(ArenaSpin(cx, cy, 142))
    for _, pete in ipairs(self:getAttackers()) do
        pete:setAnimation("dark")
        self.pete_home = { pete.x, pete.y }
        -- Pete rides off to the right
        pete:slideTo(SCREEN_WIDTH + 120, pete.y, 0.8)
    end

    -- Riders
    self.timer:every(0.32, function()
        local y = MathUtils.random(arena:getTop() - 70, arena:getBottom() + 70)
        local from_left = MathUtils.random() < 0.2
        if from_left then
            self:spawnBullet("pete_rider", -60, y, MathUtils.random(7, 10), MathUtils.random() < 0.4)
        else
            self:spawnBullet("pete_rider", SCREEN_WIDTH + 60, y, -MathUtils.random(7, 10), MathUtils.random() < 0.4)
        end
    end)

    -- Crosshair
    self.timer:script(function(wait)
        wait(0.9)
        while true do
            local soul = Game.battle.soul
            if not soul then return end
            local cross = Sprite("battle/crosshair_white", soul.x, soul.y)
            cross:setOrigin(0.5, 0.5)
            cross:setScale(2)
            cross.layer = BATTLE_LAYERS["above_bullets"]
            Game.battle:addChild(cross)
            self.cross = cross
            local t = 0
            while t < 0.75 do
                if Game.battle.soul then
                    cross.x = MathUtils.lerp(cross.x, Game.battle.soul.x, 0.12 * DTMULT)
                    cross.y = MathUtils.lerp(cross.y, Game.battle.soul.y, 0.12 * DTMULT)
                end
                t = t + DT
                wait()
            end
            cross:setSprite("battle/crosshair_red")
            Assets.playSound("noise")
            wait(0.25)
            Assets.playSound("bigcut", 0.7)
            self:spawnBullet("pete_hole", cross.x - 13, cross.y - 18)
            cross:fadeOutAndRemove(0.15)
            wait(0.45)
        end
    end)
end

function Holes:onEnd()
    if self.cross and self.cross.parent then self.cross:remove() end
    local arena = Game.battle.arena
    if arena then
        local cx, cy = arena:getCenter()
        Game.battle:addChild(ArenaSpin(cx, cy, 142, true))
    end
    local pete = Game.battle.encounter.pete
    if pete then
        pete:setAnimation("idle")
        if self.pete_home then
            pete.physics.move_target = nil
            pete:setPosition(self.pete_home[1], self.pete_home[2])
        end
    end
end

return Holes
