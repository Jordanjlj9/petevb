-- Turn 1 attack, "Lock and loaded." Rebuilt from the fight recording (part 2, 29.1-37.6) at 30 fps.
-- Times below are seconds after Pete's speech bubble closes (29.13 in the recording).
--   0.03  the box spins in and grows while the SOUL flies over from Kris
--   0.07  Pete aims at it ... 0.37 BLAM!!! (muzzle flash, "bigcut"), he recoils and slides off to
--         the right; the six shells fly up out of the top of the screen
--   0.53  the shield appears and the SOUL turns green; 0.87 the party fades out
--   1.60  a sign swings in on the right ("swallow"); 2.20 the first shot bursts out through it
--         ("break2") and it flies away in bits
--   2.2-4.7  thirteen shots from all round (light blue far off, red within 260 px), turn the
--         shield to block them ("bell")
--   4.87  the big green shell from the right. It slows against the shield and pushes through to
--         hit the whole party (6.6, "hurt"), unless you press [Z] once it is through the shield,
--         right on the SOUL, to burst it
--   7.67  the party and Pete come back; 7.97 the box spins away
local LockAndLoaded, super = Class(Wave)

local CX, CY = 321, 189   -- box centre in the recording (outer edge 251-391 x 119-258)
local RED_DIST = 260

-- { time, x, y } where each shot first shows up; they all fly at the SOUL at 33 px a frame
local SHOTS = {
    { 2.20, 628, 189 }, { 2.50, 502, 8 }, { 2.80, 319, 12 }, { 3.00, 471, 334 }, { 3.30, 323, 325 },
    { 3.47, 174, 335 }, { 3.57, 144, 15 }, { 3.70, 14, 191 }, { 4.07, 174, 335 }, { 4.13, 14, 191 },
    { 4.33, 14, 191 }, { 4.53, 628, 189 }, { 4.73, 628, 189 },
}

local function showParty(show, time)
    for _, b in ipairs(Game.battle.party) do
        b:fadeTo(show and 1 or 0, time or 0.2)
    end
end

function LockAndLoaded:init()
    super.init(self)
    -- the wave clock starts 0.5 s after the bubble closes (Kristal's DEFENDINGBEGIN), so 7.97 - 0.5
    self.time = 7.47
    self:setArenaSize(133, 132)
    self:setArenaPosition(CX, CY)
end

-- Starts as soon as the box is created (DEFENDINGBEGIN), like the recording.
function LockAndLoaded:onArenaEnter()
    self.started = true
    local battle = Game.battle
    local pete = battle.encounter.pete
    self.pete = pete
    self.pete_home = pete and { pete.x, pete.y }

    local spin = ArenaSpin(CX, CY, 141)
    spin.duration = 0.75
    battle:addChild(spin)

    self.timer:script(function(wait)
        wait(0.07)
        if pete then pete:setAnimation("dark_aimshot") end
        wait(0.3)
        -- 0.37 BLAM!!!
        Assets.playSound("bigcut")
        if pete then
            pete:setAnimation("dark_blam")
            battle:addChild(PopText("BLAM!!!", CX + 30, CY - 20, { 0.75, 0.75, 0.75 }, 16, 0.6, 0.35))
            self:ejectShells(pete.x - 40, pete.y - 120)
        end
        wait(0.1)
        -- 0.47 he slides off the right side
        if pete then pete:slideTo(pete.x + 300, pete.y, 0.17, "in-quad") end
        wait(0.2)
        if pete then pete.visible = false end
        wait(0.2)
        -- 0.87 the party fades out
        showParty(false)
        wait(0.73)
        -- 1.60 the sign swings in on the right
        self:signIn()
        wait(0.6)
        -- 2.20 onward: the shots
    end)
    for i, s in ipairs(SHOTS) do
        self.timer:after(s[1], function() self:fire(s[2], s[3], i == 1) end)
    end
    -- 4.87 the big green shell from the right (it reaches the box at 5.17)
    self.timer:after(4.87, function()
        local big = self:spawnBullet("pete_bigshot", SCREEN_WIDTH + 70, CY)
        big.physics.speed = 30
        self.big = big
    end)
    -- 7.67 the party and Pete come back
    self.timer:after(7.67, function()
        showParty(true)
        if pete and self.pete_home then
            pete.x, pete.y = self.pete_home[1], self.pete_home[2]
            pete.visible = true
            pete.alpha = 0
            pete:fadeTo(1, 0.2)
            pete:setAnimation("dark")
        end
    end)
    return true
end

function LockAndLoaded:onStart()
    -- 0.53: the shield appears and the SOUL turns green
    Game.battle:swapSoul(ShieldSoul(CX, CY))
    Game.battle.soul:setPosition(CX, CY)
end

--- The six shells from his gun fly up and out of the top of the screen (red / grey flicker).
function LockAndLoaded:ejectShells(x, y)
    for i = 1, 6 do
        local shell = Sprite(i % 2 == 0 and "bullets/pete_bullet" or "bullets/pete_bullet_blue", x + i * 9, y - i * 3)
        shell:setOrigin(0.5, 0.5)
        shell:setScale(2)
        shell.rotation = -math.pi / 2 + 0.3
        shell.layer = BATTLE_LAYERS["above_bullets"]
        shell.physics.speed_x = 3 + i * 0.6
        shell.physics.speed_y = -14 - i * 0.5
        shell.graphics.spin = 0.12
        Game.battle:addChild(shell)
        self.timer:after(0.6, function() shell:remove() end)
    end
end

--- The sign on its bar swings in from the right edge and hangs there (2x, top left at 524, 126).
function LockAndLoaded:signIn()
    Assets.playSound("swallow")
    local sign = Sprite("battle/sign", SCREEN_WIDTH + 20, 126)
    sign:setScale(2)
    sign:setFrame(1)
    sign.rotation = -0.5
    sign.layer = BATTLE_LAYERS["above_arena"]
    Game.battle:addChild(sign)
    self.timer:tween(0.1, sign, { x = 524, rotation = 0 }, "out-quad")
    self.timer:after(0.1, function() sign:play(0.08, false) end)
    self.sign = sign
end

--- The first shot bursts out through the sign: it's knocked up and off the top right corner,
--- spinning (gone in ~0.1 s, r2 31.40-31.50), leaving a few grey bits of it drifting in the air
--- (31.47-31.67).
function LockAndLoaded:signBreak()
    local sign = self.sign
    if not sign or sign:isRemoved() then return end
    Assets.playSound("break2")
    sign.physics.speed_x = 32
    sign.physics.speed_y = -40
    sign.graphics.spin = -0.5
    self.timer:after(0.25, function() sign:remove() end)
    for i = 1, 3 do
        local bit = Sprite("battle/sign_bit_" .. i, sign.x + MathUtils.random(-80, 20), sign.y + MathUtils.random(-40, 10))
        bit:setScale(2)
        bit:setColor(0.6, 0.6, 0.6)
        bit.layer = BATTLE_LAYERS["above_arena"]
        bit.physics.speed_x = MathUtils.random(-1, 1)
        bit.physics.speed_y = MathUtils.random(-1.5, 0.5)
        bit.physics.gravity = 0.05
        Game.battle:addChild(bit)
        self.timer:after(0.15, function() bit:fadeOutAndRemove(0.15) end)
    end
end

function LockAndLoaded:fire(x, y, through_sign)
    local soul = Game.battle.soul
    local tx, ty = CX, CY
    if soul then tx, ty = soul.x, soul.y end
    local dir = math.atan2(ty - y, tx - x)
    local b = self:spawnBullet("pete_shot", x, y, dir, 33, "auto", true)
    b.red_dist = RED_DIST
    b.remove_offscreen = false
    if through_sign then
        self.timer:after(0.1, function() self:signBreak() end)
    end
    return b
end

function LockAndLoaded:update()
    super.update(self)
    -- shots that miss the shield fly on through: clean them up far away
    for _, b in ipairs(self.bullets) do
        if b.x < -200 or b.x > SCREEN_WIDTH + 200 or b.y < -200 or b.y > SCREEN_HEIGHT + 200 then
            b:remove()
        end
    end
end

function LockAndLoaded:onEnd()
    showParty(true)
    if self.sign and not self.sign:isRemoved() then self.sign:remove() end
    local pete = self.pete
    if pete then
        if self.pete_home then pete.x, pete.y = self.pete_home[1], self.pete_home[2] end
        pete.visible = true
        pete.alpha = 1
        pete:setAnimation("idle")
    end
    local arena = Game.battle.arena
    if arena then
        local cx, cy = arena:getCenter()
        Game.battle:addChild(ArenaSpin(cx, cy, 141, true))
    end
end

return LockAndLoaded
