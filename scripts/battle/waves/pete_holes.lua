-- Turn 3 attack, "Let's put some holes into ya!" Rebuilt from the recording (part 2, 96.2-107.5)
-- at 30 fps. Times below are seconds after the speech bubble closes (96.2).
--   0.1   the box spins in (230 x 229, thick border); 0.9 the party fades out
--   1.8   Pete leaps off to the right and the box stretches to 300 wide
--   1.7-10.3  cowboy riders come in from the right edge at different heights and gallop left
--         across the screen (and the box), bobbing as they go
--   3.0-8.4   a crosshair keeps showing up, slides onto the SOUL (white -> yellow), turns red and
--         fires where the SOUL was
--   10.4  the party and Pete come back; 10.7 the box spins away
local Holes, super = Class(Wave)

local CX, CY = 321, 190.5
local LINE = 7
local W1, W2, H = 230, 300, 229   -- outer sizes

-- { time, entry y } for each rider (they enter at the right edge, x 626)
local RIDERS = {
    { 1.70, 308 }, { 1.90, 126 }, { 2.10, 54 }, { 2.70, 189 }, { 2.80, 78 }, { 3.50, 153 },
    { 4.10, 246 }, { 4.80, 246 }, { 4.90, 128 }, { 5.70, 306 }, { 5.80, 80 }, { 6.50, 30 },
    { 6.90, 186 }, { 7.30, 120 }, { 7.80, 246 }, { 8.40, 171 }, { 8.70, 306 }, { 9.20, 60 },
    { 9.90, 186 },
}
-- crosshair start times
local CROSS = { 3.0, 4.0, 4.5, 5.0, 5.9, 6.9, 7.4, 7.9 }

local function showParty(show)
    for _, b in ipairs(Game.battle.party) do
        b:fadeTo(show and 1 or 0, 0.2)
    end
end

function Holes:init()
    super.init(self)
    self.time = 10.2 -- 10.7 after the bubble, minus Kristal's 0.5 s DEFENDINGBEGIN
    self:setArenaSize(W1 - LINE * 2, H - LINE * 2)
    self:setArenaPosition(CX, CY)
end

function Holes:onArenaEnter()
    self.crosses = {}
    local battle = Game.battle
    local arena = battle.arena
    if arena then
        arena.line_width = LINE
        arena:setSize(W1 - LINE * 2, H - LINE * 2)
    end
    local spin = ArenaSpin(CX, CY, W1)
    spin.duration = 0.75
    battle:addChild(spin)

    local pete = battle.encounter.pete
    self.pete = pete
    self.pete_home = pete and { pete.x, pete.y }

    self.timer:after(0.9, function() showParty(false) end)
    self.timer:after(1.8, function()
        -- Pete leaps off to the right
        if pete then
            -- (97.86) DELTARUNE's jump sound as he leaps away (matched in the recording)
            Assets.playSound("jump")
            pete:slideTo(pete.x + 260, pete.y - 30, 0.25, "in-quad")
            self.timer:after(0.25, function() pete.visible = false end)
        end
        -- the box stretches to 300 wide
        if arena then
            local st = { w = W1 }
            self.timer:tween(0.3, st, { w = W2 }, "out-quad")
            self.timer:during(0.32, function()
                arena:setSize(st.w - LINE * 2, H - LINE * 2)
            end)
        end
    end)
    for i, r in ipairs(RIDERS) do
        self.timer:after(r[1], function()
            -- most of them are cowboys in hats on their horses; every fourth one is the lasso rider
            local rider = self:spawnBullet("pete_rider", 660, r[2], -8.6, false, i % 4 ~= 0)
            rider.bob = true
            rider.base_y = r[2]
            rider.bob_t = MathUtils.random() * 0.8
        end)
    end
    -- (10.28) the riders still on screen all vanish at once as the attack wraps up (part 2, 106.5)
    self.timer:after(10.28, function()
        for _, b in ipairs(self.bullets) do
            if not b:isRemoved() then b:remove() end
        end
    end)
    for _, t in ipairs(CROSS) do
        self.timer:after(t, function() self:crosshair() end)
    end
    self.timer:after(10.4, function()
        showParty(true)
        if pete and self.pete_home then
            pete.physics.move_target = nil
            pete:setPosition(self.pete_home[1], self.pete_home[2])
            pete.visible = true
            pete.alpha = 0
            pete:fadeTo(1, 0.2)
            pete:setAnimation("dark")
        end
    end)
    return true
end

function Holes:onStart() end

--- One crosshair: shows up near the SOUL, slides onto it (white -> yellow), goes red and fires.
function Holes:crosshair()
    local soul = Game.battle.soul
    if not soul then return end
    local cross = Sprite("battle/crosshair_white", soul.x + MathUtils.random(-90, 90), soul.y + MathUtils.random(-60, 60))
    cross:setOrigin(0.5, 0.5)
    cross:setScale(2)
    cross.layer = BATTLE_LAYERS["above_bullets"]
    Game.battle:addChild(cross)
    table.insert(self.crosses, cross)
    self.timer:script(function(wait)
        local t = 0
        while t < 0.3 do
            local s = Game.battle.soul
            if s then
                cross.x = MathUtils.lerp(cross.x, s.x, 0.3 * DTMULT)
                cross.y = MathUtils.lerp(cross.y, s.y, 0.3 * DTMULT)
            end
            t = t + DT
            wait()
        end
        cross:setSprite("battle/crosshair_yellow")
        wait(0.15)
        cross:setSprite("battle/crosshair_red")
        Assets.playSound("noise")
        wait(0.12)
        Assets.playSound("bigcut", 0.7)
        self:spawnBullet("pete_hole", cross.x - 13, cross.y - 18)
        cross:fadeOutAndRemove(0.15)
    end)
end

function Holes:update()
    super.update(self)
    -- riders bob up and down as they gallop (about a hop every 0.8 s)
    for _, b in ipairs(self.bullets) do
        if b.bob then
            b.bob_t = b.bob_t + DT
            b.y = b.base_y - math.abs(math.sin(b.bob_t / 0.8 * math.pi)) * 16
        end
    end
end

function Holes:onEnd()
    showParty(true)
    for _, c in ipairs(self.crosses or {}) do
        if c.parent then c:remove() end
    end
    local arena = Game.battle.arena
    if arena then
        local cx, cy = arena:getCenter()
        Game.battle:addChild(ArenaSpin(cx, cy, W2, true))
    end
    local pete = self.pete
    if pete then
        pete.physics.move_target = nil
        if self.pete_home then pete:setPosition(self.pete_home[1], self.pete_home[2]) end
        pete.visible = true
        pete.alpha = 1
        pete:setAnimation("idle")
    end
end

return Holes
