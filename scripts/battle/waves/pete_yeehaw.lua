-- Distract turn 1 attack, "A friend for a friend, let them have some fun!" (fight video ~6:10-6:30).
-- A tall box on the left, green SOUL. VB's head flies around on a green tether from Pete's back
-- and hollers "YEEEE-HAW!": a Y, then a stream of E's, sometimes a big green "HAW!", all flying left.
local YeeHaw, super = Class(Wave)

--- The party fades out while this attack's box is up (as in the video).
local function showParty(show)
    for _, b in ipairs(Game.battle.party) do
        b:fadeTo(show and 1 or 0, 0.2)
    end
end

function YeeHaw:init()
    super.init(self)
    self.time = 18.5
    self:setArenaSize(140, 320)
    self:setArenaPosition(150, 191)
end

function YeeHaw:onStart()
    showParty(false)
    local arena = Game.battle.arena
    local cx, cy = arena:getCenter()
    Game.battle:addChild(ArenaSpin(cx, cy, 160))
    Game.battle.soul:setColor(0, 1, 0)

    local pete = Game.battle.encounter.pete
    pete:setAnimation("dark")
    self.anchor_x, self.anchor_y = pete.x + 14, pete.y - 92

    -- VB's head on its tether
    local head = Sprite("bullets/vb_head", self.anchor_x, self.anchor_y)
    head:setOrigin(0.5, 0.5)
    head:setScale(2)
    head:setFrame(1)
    head.layer = BATTLE_LAYERS["above_bullets"]
    Game.battle:addChild(head)
    self.head = head

    self.timer:script(function(wait)
        wait(0.5)
        local spots = {
            { 400, 170 }, { 360, 300 }, { 330, 70 }, { 420, 250 }, { 350, 120 },
            { 390, 330 }, { 330, 200 }, { 420, 60 }, { 360, 260 }, { 400, 150 },
        }
        for n, spot in ipairs(spots) do
            -- fly to the next spot with the mouth closing
            head:setFrame(2)
            head:slideTo(spot[1], spot[2], 0.35, "out-quad")
            wait(0.4)
            -- open up...
            for f = 3, 14 do head:setFrame(f); wait(1 / 30) end
            -- ...and holler
            Assets.playSound("bigcut", 0.4)
            self:shout(head.x - 30, head.y, "letter_y", 7)
            wait(0.12)
            local count = MathUtils.random() < 0.5 and 3 or 4
            for i = 1, count do
                self:shout(head.x - 30, head.y + MathUtils.random(-18, 18), "letter_e", 7.5)
                wait(0.1)
            end
            if n % 3 == 0 then
                for f = 18, 22 do head:setFrame(f); wait(1 / 30) end
                local haw = self:shout(head.x - 60, head.y, "haw", 9)
                haw.big = true
                Game.battle:shakeCamera(2)
                wait(0.25)
            end
            for f = 14, 3, -1 do head:setFrame(f); wait(1 / 60) end
        end
        -- pull the head back in
        head:slideTo(self.anchor_x, self.anchor_y, 0.3)
        for f = 23, 27 do head:setFrame(f); wait(0.06) end
        head.visible = false
    end)
end

--- Fire one letter toward the left.
function YeeHaw:shout(x, y, tex, speed)
    local b = self:spawnBullet("pete_letter", x, y, tex, speed)
    return b
end

function YeeHaw:draw()
    -- green tether from Pete's back to VB's head
    if self.head and self.head.visible then
        love.graphics.setLineWidth(4)
        Draw.setColor(0.1, 0.85, 0.2, 1)
        love.graphics.line(self.anchor_x, self.anchor_y, self.head.x + 8, self.head.y + 6)
        love.graphics.setLineWidth(1)
        Draw.setColor(1, 1, 1, 1)
    end
    super.draw(self)
end

function YeeHaw:onEnd()
    showParty(true)
    if self.head then self.head:remove() end
    local arena = Game.battle.arena
    if arena then
        local cx, cy = arena:getCenter()
        Game.battle:addChild(ArenaSpin(cx, cy, 160, true))
    end
    local pete = Game.battle.encounter.pete
    if pete then pete:setAnimation("idle") end
end

return YeeHaw
