-- Distract turn 4 attack, "I'm a-givin' ya one second to draw a gun!" (fight video ~9:00-9:20).
-- The SOUL becomes a green cowboy-hat SOUL and can move. White cut-out cowboys line up next to Pete.
-- When the "DRAW!" sign drops, press [Z] quickly: the SOUL fires a big green bullet that knocks the
-- whole line over. Too slow, and they all shoot at you. Three rounds (1, 3, then 7 cowboys), then "STRIKE".
local Draw_, super = Class(Wave)

--- The party fades out while this attack's box is up (as in the video).
local function showParty(show)
    for _, b in ipairs(Game.battle.party) do
        b:fadeTo(show and 1 or 0, 0.2)
    end
end

function Draw_:init()
    super.init(self)
    self.time = 20
    self:setArenaSize(136, 136)
    self:setArenaPosition(157, 188)
end

function Draw_:onStart()
    showParty(false)
    local arena = Game.battle.arena
    local cx, cy = arena:getCenter()
    Game.battle:addChild(ArenaSpin(cx, cy, 136))

    local soul = Game.battle.soul
    soul:setColor(1, 1, 1)
    soul.sprite:setSprite("battle/soul_hat_green")
    soul.sprite:setScale(1.5)

    local pete = Game.battle.encounter.pete
    pete:setAnimation("dark")
    self.pete = pete

    self.clones = {}
    self.state = "wait"

    self.timer:script(function(wait)
        local rounds = { 1, 3, 7 }
        for _, count in ipairs(rounds) do
            self:lineUp(count)
            wait(1.0 + count * 0.12)
            -- DRAW!
            local sign = self:dropSign("battle/sign_draw")
            self.state = "draw"
            self.drew = false
            local t = 0
            while t < 0.55 and not self.drew do
                t = t + DT
                wait()
            end
            if self.drew then
                self:fireBack()
                wait(0.5)
                for _, c in ipairs(self.clones) do
                    c:setSprite("bullets/clone_23")
                    c:setPhysics({ speed_x = MathUtils.random(3, 7), speed_y = MathUtils.random(-8, -4), gravity = 0.6, spin = 0.2 })
                    c:fadeOutAndRemove(0.8)
                end
            else
                for i, c in ipairs(self.clones) do
                    c:setSprite("bullets/clone_12")
                    local s = Game.battle.soul
                    local dir = MathUtils.angle(c.x - 60, c.y - 10, s.x, s.y)
                    self:spawnBullet("pete_shot", c.x - 60, c.y - 10, dir, 11, "yellow")
                    Assets.playSound("bigcut", 0.5)
                    wait(0.12)
                end
                wait(0.4)
                for _, c in ipairs(self.clones) do c:fadeOutAndRemove(0.3) end
            end
            self.state = "wait"
            self.clones = {}
            sign:slideTo(sign.x, -80, 0.3)
            wait(0.6)
        end
        local strike = self:dropSign("battle/sign_strike")
        Assets.playSound("impact")
    end)
end

--- Cut-out cowboys pop up beside Pete, stacked upward.
function Draw_:lineUp(count)
    for i = 1, count do
        local c = Sprite("bullets/clone_1", 470, 300 - (i - 1) * 38)
        c:setOrigin(0.5, 1)
        c:setScale(2)
        c.layer = BATTLE_LAYERS["above_bullets"] - (i * 0.01)
        c.alpha = 0
        c:fadeTo(1, 0.15)
        Game.battle:addChild(c)
        table.insert(self.clones, c)
    end
    Assets.playSound("noise")
end

function Draw_:dropSign(tex)
    local sign = Sprite(tex, 320, -80)
    sign:setOrigin(0.5, 0)
    sign:setScale(2)
    sign:play(0.15, true)
    sign.layer = BATTLE_LAYERS["above_bullets"]
    Game.battle:addChild(sign)
    sign:slideTo(320, 0, 0.25, "out-back")
    Assets.playSound("locker")
    self.signs = self.signs or {}
    table.insert(self.signs, sign)
    return sign
end

function Draw_:fireBack()
    local s = Game.battle.soul
    local big = Sprite("bullets/green_bullet_1", s.x + 30, s.y)
    big:setOrigin(0.5, 0.5)
    big:setScale(2)
    big.layer = BATTLE_LAYERS["above_bullets"]
    big.physics.speed_x = 22
    Game.battle:addChild(big)
    big:fadeOutAndRemove(0.6)
    Assets.playSound("bigcut")
    Game.battle:shakeCamera(3)
end

function Draw_:update()
    super.update(self)
    if self.state == "draw" and Input.pressed("confirm") then
        self.drew = true
        self.state = "fired"
    end
end

function Draw_:onEnd()
    showParty(true)
    for _, c in ipairs(self.clones or {}) do c:remove() end
    for _, s in ipairs(self.signs or {}) do s:remove() end
    local soul = Game.battle.soul
    if soul and soul.sprite then
        soul.sprite:setSprite("player/heart_dodge")
        soul.sprite:setScale(1)
    end
    local arena = Game.battle.arena
    if arena then
        local cx, cy = arena:getCenter()
        Game.battle:addChild(ArenaSpin(cx, cy, 136, true))
    end
    if self.pete then self.pete:setAnimation("idle") end
end

return Draw_
