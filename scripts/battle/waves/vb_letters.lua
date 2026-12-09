-- VB's first attack (video 407.0-418.7, after "A grand finale to remember by." and the hum).
-- The box spins in green round the SOUL (native 55-137 x 54-135). VB's head goes black and
-- churns, and he screams: the letters of it, E's and the odd Y, fly out of him to the left,
-- tumbling, for about four seconds (410-414). Then his head comes through green and screaming,
-- three times: straight across the box (414.3), down from the top right (415.6), and up from
-- the bottom right (416.7). (Letters and head cut from the video: assets/sprites/weird/vb/.)
local Wave, super = Class(Wave)

local S = 2   -- the video's pixels to the screen

function Wave:init()
    super.init(self)
    self.time = 11.4
    self:setArenaSize(82 * S, 82 * S)
    self:setArenaPosition(96 * S, 95 * S)
end

function Wave:onStart()
    local arena = Game.battle.arena
    self.old_color = arena.color
    arena.color = { 0, 0.75, 0.1 }
    if Game.battle.soul then Game.battle.soul:setColor(0, 0.85, 0.1) end
    local vb = Game.battle.encounter.vb
    -- his head goes black and churns
    if vb.look then
        vb.look:setColor(0.12, 0.12, 0.16)
        vb.look:shake(2, 1, 0)
    end

    -- (410-414) the scream's letters
    self.timer:after(2.7, function()
        self.timer:everyInstant(0.1, function()
            local y = love.math.random(48, 140) * S
            local letter = love.math.random() < 0.82 and "weird/vb/letter_e" or "weird/vb/letter_y"
            local b = self:spawnBullet(letter, 262 * S, y)
            local ang = math.pi + (love.math.random() - 0.5) * 0.6
            local speed = 9 + love.math.random() * 4
            b.physics.speed_x = math.cos(ang) * speed
            b.physics.speed_y = math.sin(ang) * speed
            b.graphics.spin = (love.math.random() - 0.5) * 0.2
            b:setScale(S)
            b.damage = 10
            b.tp = 0
        end, 40)
    end)

    -- (414.3, 415.6, 416.7) the green head, three dashes, letters streaming behind it
    local dashes = {
        { 7.0, 330, 95, -1, 0 },
        { 8.3, 300, -20, -0.8, 0.6 },
        { 9.4, 300, 210, -0.8, -0.6 },
    }
    for _, d in ipairs(dashes) do
        self.timer:after(d[1], function()
            local head = self:spawnBullet("weird/vb/green_head", d[2] * S, d[3] * S)
            head:setScale(S)
            head:setOrigin(0.5, 0.5)
            head.damage = 15
            head.tp = 0
            local len = math.sqrt(d[4] * d[4] + d[5] * d[5])
            head.physics.speed_x = d[4] / len * 17
            head.physics.speed_y = d[5] / len * 17
            head.rotation = math.atan2(d[5], d[4]) - math.pi
            head.collider = CircleCollider(head, head.width / 2, head.height / 2, 30)
            self.timer:every(0.05, function()
                if head:isRemoved() then return false end
                local e = self:spawnBullet("weird/vb/letter_e", head.x - head.physics.speed_x * 4, head.y - head.physics.speed_y * 4)
                e:setScale(S * 0.8)
                e.damage = 8
                e.tp = 0
                e.alpha = 0.9
                self.timer:tween(0.4, e, { alpha = 0 }, "linear", function() e:remove() end)
            end, 12)
        end)
    end

    -- (417.3) he pulls himself back together
    self.timer:after(10.2, function()
        if vb.look then
            vb.look:stopShake()
            vb.look:setColor(1, 1, 1)
        end
    end)
end

function Wave:update()
    super.update(self)
    for _, b in ipairs(self.bullets) do
        if not b:isRemoved() and (b.x < -200 or b.x > SCREEN_WIDTH + 200 or b.y < -200 or b.y > SCREEN_HEIGHT + 200) then
            b:remove()
        end
    end
end

function Wave:onEnd()
    if Game.battle.arena then Game.battle.arena.color = self.old_color or { 0, 0.75, 0 } end
    if Game.battle.soul then Game.battle.soul:setColor(1, 0, 0) end
    local vb = Game.battle.encounter.vb
    if vb.look then vb.look:stopShake(); vb.look:setColor(1, 1, 1) end
end

return Wave
