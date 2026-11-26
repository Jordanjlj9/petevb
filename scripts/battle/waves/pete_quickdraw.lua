-- Placeholder wave: Pete fires quick three-shot bursts at the SOUL.
local Quickdraw, super = Class(Wave)

function Quickdraw:init()
    super.init(self)
    self.time = 6
end

function Quickdraw:onStart()
    self.timer:every(0.9, function()
        for _, attacker in ipairs(self:getAttackers()) do
            local x, y = attacker:getRelativePos(0, attacker.height / 2)
            local angle = MathUtils.angle(x, y, Game.battle.soul.x, Game.battle.soul.y)
            for i = -1, 1 do
                self:spawnBullet("pete_bullet", x, y, angle + i * 0.18, 9)
            end
            Assets.playSound("bigcut", 0.5)
        end
    end)
end

return Quickdraw
