-- Turn 2 attack, "There's something on your face... IT'S MY BOOT!" Rebuilt from the recording
-- (part 2, 68.9-79.4) at 30 fps. Times below are seconds after the speech bubble closes (68.93).
--   0.07  a little boot sign comes down on its chains above the box; the box spins in (229 px)
--   0.34  Pete swings ("Swing!!"); 0.87 the party fades out
--   1.00  a big boot swings in on a chain under the sign, 1.30 it lets go and drops into the box
--   1.45  it slams down (sparks), the box grows to 262 px and the boot bounces, spraying pellets
--         up out of both sides, then sinks into the bottom of the box (2.6)
--   3.2   eyes peek out of the boot; 3.38 a long white worm shoots up out of it ("bigcut") and up
--         off the top of the screen; at 5.5 its other end (another head) leaves the boot and
--         rises to hang over the box (6.2)
--   7.17  it turns sideways and spits pellets down, then is pulled back up (7.5-8.1); the boot sinks
--   8.1-8.5  pellets rain down from above while the boot sinks away; 8.97 Pete crouches and shuffles back
--   9.57  the party comes back; 9.87 the box spins away
local BootWave, super = Class(Wave)

-- how far right of his spot Pete stands while he swings the boot (part 2, 69.3-77.9)
local SWING_DX = 90

local CX = 321.5
local BOX_A = { y = 190.5, outer = 229 }   -- box while the boot comes down
local BOX_B = { y = 219, outer = 262 }     -- after it lands (bottom edge hidden under the UI)
local LINE = 7
local BOOT_REST = 353                      -- boot centre once it has sunk into the box bottom

local function showParty(show)
    for _, b in ipairs(Game.battle.party) do
        b:fadeTo(show and 1 or 0, 0.2)
    end
end

function BootWave:init()
    super.init(self)
    self.time = 9.37 -- 9.87 after the bubble, minus Kristal's 0.5 s DEFENDINGBEGIN
    self:setArenaSize(BOX_A.outer - LINE * 2, BOX_A.outer - LINE * 2)
    self:setArenaPosition(CX, BOX_A.y)
end

function BootWave:onArenaEnter()
    local battle = Game.battle
    local arena = battle.arena
    if arena then
        arena.line_width = LINE
        arena:setSize(BOX_A.outer - LINE * 2, BOX_A.outer - LINE * 2)
        -- the bottom of the bigger box sits under the battle UI, like the recording
        arena:setLayer(BATTLE_LAYERS["below_ui"] - 2)
    end
    local spin = ArenaSpin(CX, BOX_A.y, BOX_A.outer)
    spin.duration = 0.8
    battle:addChild(spin)

    -- the little boot sign on its chains
    local sign = Sprite("battle/sign_boot", CX - 4, -40)
    sign:setOrigin(0.5, 0.5)
    sign:setScale(2)
    sign.layer = BATTLE_LAYERS["above_arena"]
    battle:addChild(sign)
    self.sign = sign

    -- the boot (decoration: it doesn't hurt)
    local boot = Sprite("bullets/boot_big_4", 380, -60)
    boot:setOrigin(0.5, 0.5)
    boot:setScale(2)
    boot.rotation = 0.6
    -- drawn over the battle UI: once it sinks into the bottom of the box its shaft covers the HP bars
    boot.layer = BATTLE_LAYERS["below_bullets"]
    boot.visible = false
    battle:addChild(boot)
    self.boot = boot

    -- everything below is pinned to the time since the bubble closed, so a long bounce or a slow
    -- frame can't push the rest of the attack late
    self.boot_clock = 0
    self.timer:script(function(wait)
        local function upTo(t) while self.boot_clock < t do wait() end end
        wait(0.07)
        self.timer:tween(0.27, sign, { y = 30 }, "out-quad")
        wait(0.27)
        -- 0.34 Pete swings: he steps over to the right of the box and swings the boot once, then
        -- holds that pose (8.97 he crouches again and shuffles back to his spot, 9.1-9.65)
        Game.battle:addChild(PopText("Swing!!", 418, 142, { 0.7, 0.7, 0.7 }, 18, 0.6, -0.15))
        local pete = Game.battle.encounter.pete
        if pete then
            self.pete_home = { pete.x, pete.y }
            pete:setAnimation("dark_swing")
            pete.x = pete.x + SWING_DX
            -- (full video 246.30) his shoe drops back down out of the sky onto his bare foot, with a
            -- swoosh as it lands; he's back on both feet in his crouch, then shuffles back
            self.timer:after(8.55 - 0.34, function()
                local shoe = Sprite("bullets/boot_side", pete.x - 6, -30)
                shoe:setOrigin(0.5, 1)
                shoe:setScale(1.5)
                shoe.layer = pete.layer + 0.5
                Game.battle:addChild(shoe)
                self.timer:tween(0.25, shoe, { y = pete.y - 4 }, "in-quad", function()
                    shoe:remove()
                    Assets.playSound("swing", 0.7)
                    -- (246.38) a long thin white arc down his left side as it lands
                    local streak = Object(pete.x + 30, pete.y - 110)
                    streak.layer = pete.layer + 0.5
                    streak.draw = function(o)
                        love.graphics.setLineWidth(3)
                        Draw.setColor(1, 1, 1, o.alpha)
                        love.graphics.arc("line", "open", 0, 0, 90, 2.2, 3.7, 16)
                        love.graphics.setLineWidth(1)
                        Draw.setColor(1, 1, 1, 1)
                    end
                    Game.battle:addChild(streak)
                    streak:fadeOutAndRemove(0.12)
                    pete:setAnimation("dark")
                end)
            end)
            self.timer:after(8.97 - 0.34, function()
                pete:setAnimation("dark")
                self.timer:after(0.13, function() pete:slideTo(self.pete_home[1], self.pete_home[2], 0.55) end)
            end)
        end
        wait(0.53)
        -- 0.87 the party fades out
        showParty(false)
        wait(0.13)
        -- 1.00 the boot swings in on a chain under the sign
        boot.visible = true
        self.chain = true
        self.timer:tween(0.3, boot, { x = CX, y = 110, rotation = 0 }, "out-quad")
        wait(0.3)
        -- 1.30 it lets go
        self.chain = false
        boot.physics.speed_y = 33
        while boot.y < 235 do wait() end
        -- 1.45 it slams down
        boot.physics.speed_y = 0
        boot.y = 235
        Assets.playSound("impact")
        Game.battle:shakeCamera(3)
        self:sparks(boot.y + 50)
        self:growBox()
        self.timer:tween(0.4, sign, { y = -50 }, "in-quad")
        -- the bounce: up 37 px and down into the bottom of the box
        boot.physics.speed_y = -6
        boot.physics.gravity = 0.567
        self.bouncing = true
        wait(0.2)
        -- 1.67-2.0 pellets out of both sides
        local pairs_ = { { 251, 394, -0.10 }, { 272, 381, -0.06 }, { 247, 400, -0.12 }, { 262, 386, -0.08 } }
        for i, p in ipairs(pairs_) do
            local y = boot.y - 5
            local a = self:spawnBullet("pete_pellet", p[1], y, 0, -11, 0)
            local b = self:spawnBullet("pete_pellet", p[2], y, 0, -11, 0)
            a.ax, b.ax = p[3], -p[3]
            a.size, b.size = 0.65, 0.65
            wait(i == 3 and 0.13 or 0.1)
        end
        while self.bouncing and self.boot_clock < 3.1 do wait() end
        upTo(3.2)
        -- 3.2 eyes peek out of the boot
        boot:setSprite("bullets/boot_big_3")
        upTo(3.38)
        -- 3.38 the worm shoots up out of it
        boot:setSprite("bullets/boot_big_4")
        Assets.playSound("bigcut")
        local worm = self:spawnBullet("pete_bootworm", CX + 4, BOOT_REST - 61 + 4, BOOT_REST - 61 + 30)
        self.worm = worm
        self.worm_rising = true
        upTo(5.5)
        -- 5.5 its other end comes out of the boot and rises to hang over the box
        self.worm_rising = false
        worm.lower_head = true
        worm.bottom = BOOT_REST - 61
        self.timer:tween(0.7, worm, { bottom = 143 }, "out-quad") -- (video F 244.58: the hanging head ends at y 183)
        upTo(6.2)
        -- 6.2-7.17 it hangs there, swaying
        self.timer:tween(0.5, worm, { sway = -25 }, "in-out-sine")
        upTo(6.7)
        self.timer:tween(0.47, worm, { sway = 12 }, "in-out-sine")
        upTo(7.17)
        -- 7.17 it turns sideways, lifts a little and spits
        worm:setSide(true)
        self.timer:tween(0.25, worm, { bottom = 129 }, "out-quad")
        upTo(7.34)
        local spits = {
            { 0.00, -4, 0, 10 }, { 0.16, 4, -0.3, 11 }, { 0.16, -6, -1.2, 10 }, { 0.30, 2, 1.3, 11 },
            { 0.33, -2, 0, 12 }, { 0.43, 6, 0.6, 10 }, { 0.50, -8, -0.8, 11 }, { 0.56, 0, 0.2, 12 },
            { 0.63, 3, 1.0, 11 }, { 0.70, -3, -0.4, 12 },
        }
        for _, s in ipairs(spits) do
            self.timer:after(s[1], function()
                -- out of its snout, on the left of the sideways head (video: x 279, y 126)
                local wx = worm.cx + worm:offsetAt(worm.bottom) + worm.sway
                self:spawnBullet("pete_pellet", wx - 44 + s[2], worm.bottom + 2, s[3], s[4], 0).size = 0.65
            end)
        end
        upTo(7.5)
        -- 7.5 pulled back up and away (off the top by ~7.95); the boot starts sinking a little before
        -- and is through the bottom of the screen by 8.25 (part 2, 76.3-77.2)
        self.timer:tween(0.4, worm, { bottom = -30 }, "in-quad")
        self.timer:tween(0.6, boot, { y = SCREEN_HEIGHT + 160 }, "in-quad", function() boot.visible = false end)
        upTo(8.1)
        worm:remove()
        -- 8.1-8.5 a short shower of pellets from above, spreading out as they fall (mostly gone by 9.3)
        for i = 1, 8 do
            upTo(8.1 + (i - 1) * 0.06)
            self:spawnBullet("pete_pellet", 325 + MathUtils.random(-22, 22), -8, MathUtils.random(-38, 38) / 10, 10, 0).size = 0.65
        end
        -- 9.57 the party comes back
        upTo(9.57)
        showParty(true)
    end)
    return true
end

function BootWave:onStart() end

--- Two white streaks fly out from under the boot when it lands.
function BootWave:sparks(y)
    for _, d in ipairs({ -1, 1 }) do
        local line = Rectangle(CX + d * 75, y, 30, 3)
        line:setOrigin(0.5, 0.5)
        line:setColor(1, 1, 1)
        line.layer = BATTLE_LAYERS["above_arena"]
        line.physics.speed_x = d * 9
        line.physics.speed_y = -1
        Game.battle:addChild(line)
        line:fadeOutAndRemove(0.25)
    end
end

--- The box grows from 229 to 262 px as the boot lands (0.4 s).
function BootWave:growBox()
    local arena = Game.battle.arena
    if not arena then return end
    local st = { s = BOX_A.outer, y = BOX_A.y }
    self.timer:tween(0.4, st, { s = BOX_B.outer, y = BOX_B.y }, "out-quad")
    self.timer:during(0.42, function()
        arena:setPosition(CX, st.y)
        arena:setSize(st.s - LINE * 2, st.s - LINE * 2)
    end)
end

function BootWave:update()
    self.boot_clock = (self.boot_clock or 0) + DT
    super.update(self)
    local boot = self.boot
    if self.bouncing and boot.physics.speed_y > 0 and boot.y >= BOOT_REST then
        boot.y = BOOT_REST
        boot.physics.speed_y = 0
        boot.physics.gravity = 0
        self.bouncing = false
    end
    local worm = self.worm
    if self.worm_rising and worm and not worm:isRemoved() then
        worm.top = worm.top - 14.5 * DTMULT
        worm.phase = worm.phase + 14.5 * DTMULT
    end
    -- outward-curving pellets from the boot
    for _, b in ipairs(self.bullets) do
        if b.ax then b.physics.speed_x = b.physics.speed_x + b.ax * DTMULT end
    end
end

function BootWave:draw()
    -- the chain from the sign to the boot while it hangs
    if self.chain and self.boot and self.sign then
        love.graphics.setLineWidth(2)
        Draw.setColor(1, 1, 1, 1)
        love.graphics.line(self.sign.x, self.sign.y + 30, self.boot.x + 10, self.boot.y - 50)
        love.graphics.setLineWidth(1)
    end
    super.draw(self)
end

function BootWave:onEnd()
    showParty(true)
    if self.boot then self.boot:remove() end
    if self.sign then self.sign:remove() end
    local arena = Game.battle.arena
    if arena then
        local cx, cy = arena:getCenter()
        Game.battle:addChild(ArenaSpin(cx, cy, BOX_B.outer, true))
    end
    local pete = Game.battle.encounter.pete
    if pete then
        if self.pete_home then pete:setPosition(self.pete_home[1], self.pete_home[2]) end
        pete:setAnimation("idle")
    end
end

return BootWave
