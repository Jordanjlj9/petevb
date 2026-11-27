-- Turn 1 attack, "Lock and loaded." (video ~0:27-0:37 of the fight recording).
-- The SOUL turns green and gets a shield. A swinging sign shows which side the next shot
-- comes from; turn the shield (arrow keys) to block it. Ends with the big green bullet.
local Wave1, super = Class(Wave)

--- The party fades out while this attack's box is up (as in the video).
local function showParty(show)
    for _, b in ipairs(Game.battle.party) do
        b:fadeTo(show and 1 or 0, 0.2)
    end
end

local DIRS = {
    right = 0, left = math.pi, up = -math.pi / 2, down = math.pi / 2,
    up_right = -math.pi / 4, down_right = math.pi / 4,
    up_left = -3 * math.pi / 4, down_left = 3 * math.pi / 4,
}

local PATTERN = {
    { "right", "red" }, { "up_right", "blue" }, { "left", "blue" }, { "right", "red" },
    { "down_right", "blue" }, { "up", "red" }, { "right", "red" }, { "down_left", "blue" },
}

function Wave1:init()
    super.init(self)
    self.time = 10.6 -- long enough for the big green shell to push through (or bounce back)
    self:setArenaSize(142, 142)
end

function Wave1:onStart()
    showParty(false)
    local arena = Game.battle.arena
    local cx, cy = arena:getCenter()

    Game.battle:swapSoul(ShieldSoul(cx, cy))
    Game.battle.soul:setPosition(cx, cy)

    Game.battle:addChild(ArenaSpin(cx, cy, 142))
    local pete = self:getAttackers()[1]
    if pete then
        pete:setAnimation("dark_shoot")
        Game.battle:addChild(PopText("BLAM!!", pete.x - 150, pete.y - 150, { 0.6, 0.6, 0.6 }, 20, 0.9, 0.3))
    end
    Assets.playSound("bigcut")

    self.timer:script(function(wait)
        wait(0.8)
        for _, shot in ipairs(PATTERN) do
            local angle = DIRS[shot[1]]
            self:showSign(cx, cy, angle)
            wait(0.45)
            local dist = 300
            self:spawnBullet("pete_shot", cx + math.cos(angle) * dist, cy + math.sin(angle) * dist,
                angle + math.pi, 10, shot[2], true)
            Assets.playSound("bigcut", 0.6)
            wait(0.35)
        end
        -- The big one, straight from the right
        self:showSign(cx, cy, 0)
        wait(0.6)
        local big = self:spawnBullet("pete_bigshot", SCREEN_WIDTH + 60, cy)
        big.physics.speed = 14
        Assets.playSound("bigcut")
    end)
end

function Wave1:showSign(cx, cy, angle)
    if self.sign then self.sign:remove() end
    local sign = Sprite("battle/sign", cx + math.cos(angle) * 125, cy + math.sin(angle) * 125)
    sign:setOrigin(0.5, 0)
    sign:setScale(2)
    sign.rotation = angle
    sign:play(0.08, false)
    sign.layer = BATTLE_LAYERS["above_arena"]
    Game.battle:addChild(sign)
    self.sign = sign
    self.timer:after(0.7, function() if sign.parent then sign:fadeOutAndRemove(0.2) end end)
end

function Wave1:onEnd()
    showParty(true)
    if self.sign and self.sign.parent then self.sign:remove() end
    local arena = Game.battle.arena
    if arena then
        local cx, cy = arena:getCenter()
        Game.battle:addChild(ArenaSpin(cx, cy, 142, true))
    end
    local pete = Game.battle.encounter.pete
    if pete then pete:setAnimation("idle") end
end

return Wave1
