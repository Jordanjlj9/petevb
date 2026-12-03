-- Mimiquin, turn 2 (weird route video 88.8-98): it flashes back into the mannequin and its white,
-- cracked heart comes out in the box and hunts the SOUL down. Once it catches it, it clings on
-- and takes a chunk every ~0.45 s (31, 28, 29...) until Kris is nearly out, then shatters.
local Wave, super = Class(Wave)

function Wave:init()
    super.init(self)
    self.time = -1
    self:setArenaSize(182, 178)
    self:setArenaPosition(319, 187)
end

function Wave:onStart()
    local mimi = Game.battle.encounter.mimi
    self.timer:after(0.9, function()
        mimi:flash()
        mimi:setForm("mannequin")
    end)
    self.timer:after(1.35, function()
        local ax, ay = Game.battle.arena:getCenter()
        self.heart = self:spawnBullet("mimi_heartb", ax + 60, ay - 18)
        self.heart.wave = self
    end)
end

function Wave:update()
    super.update(self)
    if self.heart and self.heart.done and not self.ending then
        self.ending = true
        self.timer:after(1.2, function() self.finished = true end)
    end
end

function Wave:canEnd()
    return self.finished
end

return Wave
