-- VB's attacks, STAND-INS: simple patterns so the fight plays all the way through while the real
-- ones get built. Which one runs is the encounter's `pattern` (the turn's `wave` in TURNS). To make
-- one look like the video, write a wave file for it (see docs/DIY_GUIDE.md, part 5) and put
-- that file's name in TURNS instead.
--   letters  (407-418) things raining down          friends (431-440) heads circle, then rush in
--   horses   (494-516) streams from the side          puppet  (539-557) a tall box, falling bits
--   cowboy   (575-602) shots from the right           boot    (630-645) stomps from above
--   spiky    (672-690) bursts from the middle
local Wave, super = Class(Wave)

function Wave:init()
    super.init(self)
    self.time = 10
    self.pattern = Game.battle.encounter.pattern or "letters"
    if self.pattern == "puppet" then
        self:setArenaSize(110, 180)
    else
        self:setArenaSize(142, 142)
    end
end

function Wave:bullet(x, y, vx, vy, dmg)
    local b = self:spawnBullet("weird/vb/pellet", x, y)
    b.physics.speed_x = vx or 0
    b.physics.speed_y = vy or 0
    b.damage = dmg or 6
    b.tp = 0                -- ("TP Gain reduced": grazing gives nothing here)
    b.remove_offscreen = true
    return b
end

function Wave:onStart()
    local a = Game.battle.arena
    local p = self.pattern
    if p == "letters" or p == "puppet" then
        self.timer:every(p == "puppet" and 0.2 or 0.28, function()
            self:bullet(a.left + love.math.random(8, a.width - 8), a.top - 16, 0, 3.5 + love.math.random() * 2)
        end)
    elseif p == "horses" then
        self.timer:every(0.6, function()
            local y = a.top + love.math.random(10, a.height - 10)
            for i = 0, 3 do
                self.timer:after(i * 0.08, function() self:bullet(a.right + 20, y, -7, 0) end)
            end
        end)
    elseif p == "cowboy" then
        self.timer:every(0.45, function()
            local soul = Game.battle.soul
            local x, y = a.right + 30, a.top + love.math.random(0, a.height)
            local ang = math.atan2(soul.y - y, soul.x - x)
            self:bullet(x, y, math.cos(ang) * 6, math.sin(ang) * 6)
        end)
    elseif p == "boot" then
        self.timer:every(0.9, function()
            local x = a.left + love.math.random(16, a.width - 16)
            for i = -1, 1 do self:bullet(x + i * 14, a.top - 16, 0, 8, 12) end
        end)
    elseif p == "spiky" then
        self.timer:every(0.8, function()
            local n = 10
            local off = love.math.random() * math.pi
            for i = 1, n do
                local ang = off + i * math.pi * 2 / n
                self:bullet(a.x, a.y, math.cos(ang) * 3, math.sin(ang) * 3)
            end
        end)
    elseif p == "friends" then
        -- the "Friends": a ring of heads round the SOUL... and then they all come for it
        self.time = 7
        local heads = {}
        for i = 1, 8 do
            local h = self:spawnBullet("weird/vb/pellet", a.x, a.y)
            h.damage = 29
            h.tp = 0
            h.collidable = false
            h.alpha = 0.6
            heads[i] = h
        end
        local t = 0
        self.timer:during(4.5, function()
            t = t + DT
            local soul = Game.battle.soul
            for i, h in ipairs(heads) do
                local ang = t * 1.5 + i * math.pi / 4
                h.x, h.y = soul.x + math.cos(ang) * 60, soul.y + math.sin(ang) * 60
            end
        end, function()
            local soul = Game.battle.soul
            for _, h in ipairs(heads) do
                h.alpha = 1
                h.collidable = true
                local ang = math.atan2(soul.y - h.y, soul.x - h.x)
                h.physics.speed_x, h.physics.speed_y = math.cos(ang) * 6, math.sin(ang) * 6
            end
        end)
    end
end

function Wave:update()
    super.update(self)
    -- (stand-in shots vanish once they're well past the box, instead of crossing the HUD)
    local a = Game.battle.arena
    for _, b in ipairs(self.bullets) do
        if not b:isRemoved() and (b.y > a.bottom + 24 or b.y < a.top - 60 or b.x < a.left - 80 or b.x > a.right + 80) then
            b:remove()
        end
    end
end

return Wave
