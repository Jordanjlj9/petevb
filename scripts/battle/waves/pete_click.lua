-- Pete's revolver is empty, so there's no real attack this turn: just a click.
-- TODO: replace once the rest of the fight is recorded.
local Click, super = Class(Wave)

function Click:init()
    super.init(self)
    self.time = 1.2
    self:setArenaSize(142, 142)
end

function Click:onStart()
    local arena = Game.battle.arena
    local cx, cy = arena:getCenter()
    Game.battle:addChild(ArenaSpin(cx, cy, 142))
    Assets.playSound("locker")
end

function Click:onEnd()
    local arena = Game.battle.arena
    if arena then
        local cx, cy = arena:getCenter()
        Game.battle:addChild(ArenaSpin(cx, cy, 142, true))
    end
end

return Click
