-- Placeholder wave: shots come in from the left and right edges of the box, alternating.
local Crossfire, super = Class(Wave)

function Crossfire:init()
    super.init(self)
    self.time = 6
end

function Crossfire:onStart()
    local arena = Game.battle.arena
    local side = 1
    self.timer:every(0.35, function()
        local y = MathUtils.random(arena.top + 8, arena.bottom - 8)
        if side == 1 then
            self:spawnBullet("pete_bullet", arena.left - 30, y, 0, 7)
        else
            self:spawnBullet("pete_bullet", arena.right + 30, y, math.pi, 7)
        end
        side = -side
    end)
end

return Crossfire
