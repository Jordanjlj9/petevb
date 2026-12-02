-- Turn 10: THE GRAND FINALE (part 4, 109.45-175.0). One long attack in four parts:
--  1. 109.5-113.6  Pete lassos Kris's SOUL, whirls it round and flings it up off the screen; it
--                  falls back down through a grey flash, a white screen and black ink splats.
--  2. 113.6-143.4  The stage: spotlights, cowboy Susie and Ralsei, Pete's announcer lines. Green hat SOUL
--                  with the shield in the middle box; shots from every side (light blue -> red),
--                  gold cartridges circling in, YEE-HAW, a big green shell or two.
--  3. 143.4-166.5  "...SOUL": the box folds away, Pete's giant head. The hat SOUL
--                  slides along the bottom. FRIEND INSIDE ME pours out of his mouth, dynamite
--                  tumbles down from his head, green goo splats on his face and drips off: catch
--                  it on the SOUL to fling it back at him. Three hits (SLAM! POW! KA-BLAM!).
--  4. 166.5-175    His head goes dark, a giant bandaged bullet comes down tip first, splats into
--                  white, back to the battle.
-- Times are recording times (seconds into part 4); at(t) turns them into wave time.
local Finale, super = Class(Wave)

local T0 = 109.45
local function at(t) return t - T0 end
local CX, CY = 320, 237
local R, TR, T, TL, L, BL, B, BR = 0, -math.pi / 4, -math.pi / 2, -3 * math.pi / 4, math.pi, 3 * math.pi / 4, math.pi / 2, math.pi / 4

-- stage shots, from the recording (time = first seen at the edge of the screen)
local STAGE = {
    { 123.7, T }, { 124.1, T }, { 124.5, B }, { 124.8, T }, { 124.8, TR }, { 125.1, R }, { 125.5, L },
    { 125.9, TL }, { 126.1, TR }, { 126.3, R }, { 126.7, B }, { 126.7, R }, { 127.0, L }, { 127.3, TL },
    { 127.7, TR }, { 129.0, BR }, { 129.5, BL }, { 129.8, B }, { 130.0, B }, { 131.4, T },
    { 132.9, R }, { 133.0, R }, { 133.1, R }, { 133.6, BR }, { 134.2, B }, { 134.6, BL }, { 135.0, TR },
    { 136.5, BL }, { 136.5, TR }, { 137.2, TL }, { 137.9, B }, { 138.1, TR }, { 138.5, T },
    { 138.5, R }, { 138.6, R }, { 138.7, R }, { 138.8, R }, { 139.0, L }, { 139.1, L }, { 139.2, L },
    { 139.4, TR }, { 139.7, T }, { 139.7, TL },
}
-- gold cartridges: spawn time, clockwise?  (they start near the top and dive in from a side)
local GOLD = {
    { 127.5, true }, { 127.9, false }, { 128.3, true }, { 128.7, false },
    { 134.1, true }, { 134.5, false }, { 134.9, true }, { 135.3, false },
    { 140.6, true }, { 141.1, false }, { 141.5, true }, { 141.9, false },
}
-- big green shells
local GREEN = { { 131.5, T }, { 139.9, R } }

-- the SOUL on the end of his lasso (109.77-110.97), tracked in the recording (screen position)
local HEART_PATH = {
    { 109.83, 111, 160 }, { 109.90, 132, 168 }, { 109.97, 151, 177 }, { 110.03, 203, 199 },
    { 110.10, 276, 231 }, { 110.17, 320, 250 }, { 110.23, 391, 289 }, { 110.30, 410, 302 },
    { 110.37, 440, 311 }, { 110.43, 462, 301 }, { 110.50, 469, 288 }, { 110.57, 478, 248 },
    { 110.63, 479, 220 }, { 110.70, 475, 149 }, { 110.77, 462, 58 }, { 110.83, 458, 35 },
    { 110.90, 449, 1 }, { 110.97, 447, -30 },
}
-- ...and falling back down into the middle after he's flung it away
local HEART_FALL = {
    { 111.30, 405, -12 }, { 111.33, 404, 1 }, { 111.43, 398, 10 }, { 111.50, 389, 35 },
    { 111.60, 378, 67 }, { 111.70, 359, 124 }, { 111.80, 347, 159 }, { 111.90, 337, 187 },
    { 112.00, 327, 218 }, { 112.10, 322, 231 }, { 112.17, 320, 237 }, { 112.25, 320, 238 },
}
-- where the rope leaves his hand in each pose (pixels of the 90x97 lasso frames)
local HANDS = { throw = { 4, 71 }, spin = { 80, 45 }, hold = { 58, 3 } }

function Finale:init()
    super.init(self)
    self.time = -1
    self:setArenaSize(140, 140)
    self:setArenaPosition(CX, CY)
    self.hits = 0
    self.gen = 0
    self.no_darken = true
    -- (it can't kill you: you're left on 1 HP, like the ShadowCrystal fights)
    Game.battle.encounter.no_death = true
end

-- In the recording no box appears at first: the lasso goes straight for the SOUL.
-- Everything starts as soon as the bubble closes (Kristal's DEFENDINGBEGIN), like the recording.
function Finale:onArenaEnter()
    self:begin()
    return true
end

function Finale:onStart() end

function Finale:begin()
    local battle = Game.battle
    local arena = battle.arena
    arena.visible = false
    self.arena = arena
    battle.soul.visible = false
    battle.soul.collidable = false
    self.pete = battle.encounter.pete
    self.pete:setAnimation("dark")

    -- black cover over the battle (party, background, later the UI too)
    self.cover = Rectangle(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
    self.cover:setColor(0, 0, 0)
    self.cover.alpha = 0
    self.cover.layer = BATTLE_LAYERS["below_battlers"] + 1
    battle:addChild(self.cover)

    -- the red SOUL we see during the throw
    self.heart = Sprite("player/heart", 0, 0)
    self.heart:setOrigin(0.5, 0.5)
    self.heart:setColor(1, 0, 0)
    self.heart:setScale(1.5)
    self.heart.layer = BATTLE_LAYERS["top"] - 5
    battle:addChild(self.heart)
    local kris = battle.party[1]
    local sx, sy = kris:getRelativePos(kris.width / 2, kris.height / 2)
    if kris.getSoulPosition then sx, sy = kris:getSoulPosition() end
    self.heart:setPosition(sx, sy)
    self.rope = nil

    self.timer:script(function(wait) self:runScript(wait) end)
end

--- Where the rope leaves Pete's hand right now (battle coordinates).
function Finale:handPos()
    local pete = self.pete
    local h = HANDS[self.hand or "throw"]
    if pete.sprite then
        return pete.sprite:getRelativePos(h[1], h[2], Game.battle)
    end
    return pete.x - 50, pete.y - 70
end

--- The green lasso: from his hand to the flying loop / the SOUL / the loop left dangling.
function Finale:drawRope()
    if not self.rope or not self.pete then return end
    local hx, hy = self:handPos()
    local tx, ty
    if self.loop_xy then
        tx, ty = self.loop_xy[1], self.loop_xy[2]
    elseif self.loop_up then
        tx, ty = hx + 2, hy - 28
    elseif self.heart and self.heart.visible then
        tx, ty = self.heart.x, self.heart.y
    end
    if not tx then return end
    love.graphics.setLineStyle("rough")
    love.graphics.setLineWidth(1)
    Draw.setColor(0.2, 0.75, 0.2, 1)
    love.graphics.line(hx, hy, tx, ty)
    if self.loop_xy or self.loop_up then
        love.graphics.setLineWidth(2)
        Draw.setColor(0.75, 0.75, 0.75, 1)
        love.graphics.circle("line", tx, ty - 4, 5)
    end
    love.graphics.setLineWidth(1)
    Draw.setColor(1, 1, 1, 1)
end

function Finale:runScript(wait)
    local battle = Game.battle
    local pete = self.pete
    local heart = self.heart
    local function waitUntil(rec)
        local target = at(rec)
        while self.clock < target do wait() end
    end
    self.clock = 0

    -- rope renderer above the battlers
    local rope = Object(0, 0)
    rope.layer = BATTLE_LAYERS["top"] - 6
    rope.draw = function() self:drawRope() end
    battle:addChild(rope)

    ------------------------------------------------------------------ 1. the throw
    -- (109.4) he throws the lasso: the loop flies across to Kris
    pete:setAnimation("flasso_throw")
    self.hand = "throw"
    Assets.playSound("whip_throw_only")
    heart.visible = false
    self.loop_xy = nil
    self.rope = true
    local kx, ky = heart.x, heart.y
    local hx0, hy0 = self:handPos()
    local lt0 = self.clock
    while self.clock < at(109.70) do
        local k = math.min(1, (self.clock - lt0) / (at(109.67) - lt0))
        k = 1 - (1 - k) ^ 1.5
        self.loop_xy = { hx0 + (kx - hx0) * k, hy0 + (ky - hy0) * k - math.sin(k * math.pi) * 18 }
        wait()
    end
    -- (109.70) caught! the screen flashes grey and goes dark; Kris's SOUL is on the end of it
    self.loop_xy = nil
    heart.visible = true
    self.timer:tween(0.17, self.cover, { alpha = 0.85 })
    waitUntil(109.85)
    for _, b in ipairs(battle.party) do b.alpha = 0 end
    -- ...(110.4) and holds the lasso up over his head; the SOUL swings up past him and out the top
    local path = { { 109.77, kx, ky } }
    for _, pnt in ipairs(HEART_PATH) do table.insert(path, pnt) end
    self.heart_path = path
    -- (109.9-110.33) he spins round like a twister, yanking the SOUL across and under him...
    waitUntil(109.9)
    pete:setAnimation("dark_flasso_spin")
    self.hand = "spin"
    waitUntil(110.38)
    pete:setAnimation("dark_flasso_hold")
    self.hand = "hold"
    waitUntil(110.93)
    -- (110.93-111.55) the view follows it up: Pete, the background and the HP row slide down out
    -- of the picture (the loop is left dangling over his hand)
    self.loop_up = true
    local pan = { y = 0 }
    local movers = { pete, battle.background, battle.battle_ui }
    local base = {}
    for i, o in ipairs(movers) do if o then base[i] = o.y end end
    self.timer:tween(0.62, pan, { y = 380 }, "linear")
    self.panning = true
    self.timer:during(0.62, function()
        if not self.panning then return end
        for i, o in ipairs(movers) do if o and base[i] then o.y = base[i] + pan.y end end
    end)
    self.pan_restore = function()
        self.panning = false
        for i, o in ipairs(movers) do if o and base[i] then o.y = base[i] end end
        self.pan_restore = nil
    end
    Assets.playSound("whip_crack_only")
    -- the background goes black behind him (he stays visible as he slides away)
    self.timer:tween(0.35, self.cover, { alpha = 1 })
    battle.tension_bar.visible = false
    waitUntil(111.0)
    self.heart_path = nil
    heart:setPosition(heart.x, -40)
    -- (111.33-112.17) the SOUL comes falling back down into the middle
    waitUntil(111.3)
    self.heart_path = HEART_FALL
    waitUntil(111.55)
    self.rope = nil
    pete.visible = false
    self.cover.layer = BATTLE_LAYERS["above_ui"] - 1
    waitUntil(111.75)
    -- (111.77-112.17) the screen fades up from grey to white, then (112.10-113.03) black ink
    -- spreads down from the top until it's all black again: the ink frames are traced from the
    -- recording (finale/ink_1..24, 640x480)
    local flash = Rectangle(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
    flash.layer = BATTLE_LAYERS["above_ui"]
    flash:setColor(0.17, 0.17, 0.17)
    battle:addChild(flash)
    Assets.playSound("bell")
    local grey = { v = 0.17 }
    self.timer:tween(0.4, grey, { v = 1 }, "linear")
    self.timer:during(0.42, function() flash:setColor(grey.v, grey.v, grey.v) end)
    waitUntil(112.10)
    local INK_T = { 0.0, 0.033, 0.067, 0.1, 0.167, 0.2, 0.233, 0.267, 0.333, 0.367, 0.4, 0.433, 0.5,
        0.533, 0.567, 0.6, 0.667, 0.7, 0.733, 0.767, 0.833, 0.867, 0.9, 0.933 }
    local ink = Sprite("finale/ink_1", 0, 0)
    ink.layer = BATTLE_LAYERS["above_ui"] + 1
    battle:addChild(ink)
    local t0 = self.clock
    while self.clock - t0 < 0.97 do
        local f = 1
        for i, it in ipairs(INK_T) do if self.clock - t0 >= it then f = i end end
        ink:setSprite("finale/ink_" .. f)
        wait()
    end
    flash:setColor(0, 0, 0)
    ink:remove()
    -- everything is covered now: put Pete, the background and the HP row back where they were
    if self.pan_restore then self.pan_restore() end
    waitUntil(113.4)
    flash:remove()

    ------------------------------------------------------------------ 2. the stage
    -- (114.04) the battle theme starts again from the top with the stage (r4: the recording's
    -- music here lines up with pete_battle.ogg from 0 s)
    local enc = battle.encounter
    waitUntil(113.6)
    self.timer:after(math.max(0, at(114.04) - self.clock), function() enc:resumeBattleMusic(0) end)
    local stage = FinaleStage(113.6)
    battle:addChild(stage)
    self.finale_stage = stage
    -- shots and cartridges, all scheduled from the recording
    for _, s in ipairs(STAGE) do
        self.timer:after(at(s[1]) - self.clock, function() PeteFireAt(self, CX, CY, s[2], 16) end)
    end
    for _, g in ipairs(GOLD) do
        self.timer:after(at(g[1]) - self.clock, function()
            if g[2] then
                self:spawnBullet("pete_orbit", CX, CY, -1.9, 0, 1.9, 195, 163)
            else
                self:spawnBullet("pete_orbit", CX, CY, -1.24, math.pi, -1.9, 195, 163)
            end
        end)
    end
    for _, g in ipairs(GREEN) do
        self.timer:after(at(g[1]) - self.clock, function()
            local dx, dy = math.cos(g[2]), math.sin(g[2])
            local shell = self:spawnBullet("pete_bigshot", CX + dx * 420, CY + dy * 340)
            shell.physics.direction = g[2] + math.pi
            shell.physics.speed = 15
            shell.rotation = g[2]
        end)
    end
    -- YEE-HAW at 136.7: the letters fly in from the left, HAW from the right
    self.timer:after(at(136.7) - self.clock, function()
        for _, l in ipairs({ { "bullets/letter_y", -30, CX - 92 }, { "bullets/letter_e", -60, CX - 72 }, { "bullets/haw", SCREEN_WIDTH + 60, CX + 112 } }) do
            local spr = Sprite(l[1], l[2], CY)
            spr:setOrigin(0.5, 0.5); spr:setScale(2)
            spr.layer = BATTLE_LAYERS["above_bullets"]
            battle:addChild(spr)
            spr:slideTo(l[3], CY, 0.35, "out-quad")
            self.timer:after(0.9, function() spr:fadeOutAndRemove(0.3) end)
        end
    end)

    -- the box spins in at 117.4 and the SOUL becomes the green hat SOUL with the shield
    waitUntil(117.4)
    battle:addChild(ArenaSpin(CX, CY, 140))
    waitUntil(117.85)
    self.arena.visible = true
    heart:remove()
    battle:swapSoul(ShieldSoul(CX, CY))
    battle.soul:setPosition(CX, CY)
    battle.soul.sprite:setSprite("battle/soul_hat_green")
    battle.soul.sprite:setColor(1, 1, 1)
    battle.soul.sprite:setScale(1.5)

    ------------------------------------------------------------------ 3. the head
    waitUntil(143.25)
    -- (143.4) the music cuts out as the box is swallowed up and the head looms in
    self.timer:after(math.max(0, at(143.4) - self.clock), function()
        enc:stopMusic()
        Assets.playSound("ominous")
    end)
    -- the box folds away into the head
    self.timer:tween(0.25, self.arena, { scale_x = 0, scale_y = 0 }, "in-quad")
    self.timer:tween(0.3, stage, { alpha = 0 })
    waitUntil(143.5)
    self.arena.visible = false
    stage:remove()
    for _, b in ipairs(self.bullets) do if b.parent then b:remove() end end
    local head = FinaleHead()
    battle:addChild(head)
    self.head = head
    head.soul_text = 0.8
    battle:swapSoul(HatSoul(CX, 408))
    battle.soul:setPosition(CX, 303)
    battle.soul.lock_y = 303
    self.timer:tween(0.9, battle.soul, { lock_y = 408 }, "out-quad")

    -- (148.2) the battle theme comes back in, from where it left off before the finale
    waitUntil(148.2)
    enc:resumeBattleMusic()
    waitUntil(148.25)
    self.timer:tween(0.15, head, { aim = 1 }, "out-quad")
    self:showDraw()
    waitUntil(148.75)
    -- The fight with the head, as in the recording (148.75-166.25), repeating until he's been hit
    -- three times:
    --   letters pour out of his mouth (FRIEND INSIDE ME) and rain down round the SOUL;
    --   five sticks of dynamite fly out of his head and tumble down onto the SOUL's row (the green
    --   ones just bounce off you); green goo splats onto his face, slides off and drips down:
    --   catch it on the SOUL and it's flung back into his face. SLAM! / POW! / KA-BLAM!
    --   After each hit he spits shells up out of his head and it all starts again.
    local cycle = 0
    local letters_at = self.clock
    head:play("letters")
    self:letterFountain()
    while self.hits < 3 do
        cycle = cycle + 1
        -- the dynamite (150.5 / 157.2 / 163.0)
        while self.clock < letters_at + (cycle == 1 and 1.75 or 1.9) do wait() end
        head:play("shots")
        self:throwDynamite(cycle)
        -- (151.0) while they tumble, more letters spill out of his mouth sideways
        wait(0.5)
        head:play("letters")
        self:letterSpread()
        wait(Registry.getBullet("pete_dynamite").LAND_TIME - 0.5 + 0.18)
        -- the goo on his face (152.25 / 158.9 / 164.75)
        local before = self.hits
        self.slime_result = nil
        self:spawnSlime(cycle)
        -- the letters start again while it slides off his face (152.85)
        wait(0.6)
        if self.slime_result == nil then
            head:play("letters")
            letters_at = self.clock
            self:letterFountain()
        end
        while self.slime_result == nil do wait() end
        if self.hits > before then
            -- (153.67-154.3) SLAM!: everything on screen fades, his head reels and dims
            wait(0.6)
            if self.hits >= 3 then break end
            head:play("shots")
            self:shellFountain()
            wait(0.45)
            head:play("letters")
            letters_at = self.clock
            self:letterFountain()
        end
    end

    ------------------------------------------------------------------ 4. the bullet, white flash, back
    -- (166.5-169.5) his head goes dark and still; the revolvers fade away
    head:play("dark")
    self.timer:tween(0.8, head, { darken = 0.45 })
    wait(0.4)
    self.timer:tween(0.3, head, { gun_alpha = 0 })
    wait(2.5)
    -- (169.75-172.6) a giant bandaged bullet comes down from the top, tip first, over his head
    head.bullet_y = -20
    Assets.playSound("petevb_fallwhistle")
    self.timer:tween(2.85, head, { bullet_y = 382 }, "linear")
    wait(2.95)
    -- (172.75) it splats into a white blob that fills the screen
    head.bullet_splat = 0
    Assets.playSound("explosion")
    self.timer:tween(0.25, head, { bullet_splat = 1 }, "in-quad")
    wait(0.25)
    head.white = 1
    -- all white now (the SOUL too) until the battle comes back (173.0-175.0)
    if battle.soul then battle.soul.visible = false end
    wait(2.0)
    self:setFinished()
end

--- FRIEND INSIDE ME: the letters pop out of his mouth one after another (0.1 s apart), fly up
--- over his head and fall down either side (r4 148.75-150.6).
local LETTERS = {
    -- letter, sideways speed, upward speed (px/s)
    { "F", 80, -460 }, { "R", 130, -540 }, { "I1", -130, -560 }, { "E1", -150, -520 },
    { "N1", 60, -580 }, { "D1", -100, -500 }, { "I2", 110, -520 }, { "N2", 70, -560 },
    { "S", -90, -540 }, { "I3", 120, -500 }, { "D2", -70, -560 }, { "E2", -160, -520 },
    { "M", 90, -540 }, { "E3", -120, -560 },
}
function Finale:letterFountain()
    local gen = self.gen
    for i, l in ipairs(LETTERS) do
        self.timer:after((i - 1) * 0.1, function()
            if self.gen ~= gen or self.hits >= 3 or not self.head then return end
            local b = self:spawnBullet("pete_spell", 325, 205, "finale/letters/" .. l[1], l[2], l[3], 900)
            b.destroy_on_hit = false
        end)
    end
end

--- The letters again, but spilling out sideways from his mouth a few at a time and sinking
--- (r4 151.0-152.3: F R I, then E N D, then I N S I D E, then M E).
local SPREAD = {
    -- delay, { letter, sideways speed }..., upward speed, gravity
    { 0.0, { { "F", -300 }, { "R", 250 }, { "I1", -85 } }, -250, 1150 },
    { 0.5, { { "E1", 250 }, { "N1", 110 }, { "D1", -230 } }, -170, 1100 },
    { 0.85, { { "I2", -270 }, { "N2", 150 }, { "S", 40 }, { "I3", -110 }, { "D2", 90 }, { "E2", 230 } }, -120, 700 },
    { 1.25, { { "M", -180 }, { "E3", 180 } }, -200, 1000 },
}
function Finale:letterSpread()
    local gen = self.gen
    for _, g in ipairs(SPREAD) do
        for j, l in ipairs(g[2]) do
            self.timer:after(g[1] + (j - 1) * 0.03, function()
                if self.gen ~= gen or self.hits >= 3 or not self.head then return end
                local b = self:spawnBullet("pete_spell", 300 + MathUtils.random(-6, 6), 215, "finale/letters/" .. l[1], l[2], g[3], g[4])
                b.destroy_on_hit = false
            end)
        end
    end
end

--- After a hit, little shells shoot up out of the top of his head and rain down (154.25-156).
function Finale:shellFountain()
    local gen = self.gen
    for i = 1, 16 do
        self.timer:after((i - 1) * 0.11, function()
            if self.gen ~= gen or self.hits >= 3 or not self.head then return end
            local side = (i % 2 == 0) and 1 or -1
            local vx = side * MathUtils.random(30, 190)
            local b = self:spawnBullet("pete_spell", 320 + MathUtils.random(-8, 8), 70, "bullets/small_shot", vx, MathUtils.random(-430, -300), 900, MathUtils.random(-7, 7))
            b:setScale(1.5)
            b.damage = 14
            b.destroy_on_hit = false
        end)
    end
    Assets.playSound("bigcut", 0.5)
end

-- which of the five sticks are green, per round (r4: the 3rd; then the 1st and 4th; then 2nd and 5th)
local GREEN_STICKS = { { [3] = true }, { [1] = true, [4] = true }, { [2] = true, [5] = true } }
function Finale:throwDynamite(cycle)
    local greens = GREEN_STICKS[((cycle - 1) % #GREEN_STICKS) + 1]
    for slot = 1, 5 do
        local b = self:spawnBullet("pete_dynamite", slot, greens[slot] or false)
        b.destroy_on_hit = false
    end
    -- (r4 150.56 / 157.19 / 162.99: DELTARUNE's battle-enter swoosh)
    Assets.playSound("battleenter")
end

-- the goo slides off his face: straight down the middle, then off to the right, then the left
local SLIME_SIDES = { { 306, 0 }, { 412, 230 }, { 228, -230 } }
function Finale:spawnSlime(cycle)
    local side = SLIME_SIDES[cycle] or SLIME_SIDES[MathUtils.randomInt(1, #SLIME_SIDES + 1)]
    self:spawnBullet("pete_slime", 300, 232, side[1], side[2], self)
    Assets.playSound("bump", 0.7)
end

--- The goo was caught and flung back into his face (hit = true), or it fell away.
function Finale:slimeDone(hit)
    if hit then self:headHit() end
    self.slime_result = hit
end

function Finale:update()
    self.clock = (self.clock or 0) + DT
    -- no box in the recording here: hide Kristal's spinning box-appears effect
    if self.clock < 0.8 then
        for _, c in ipairs(Game.battle.children) do
            if isClass(c) and c:includes(ArenaSprite) then c.visible = false end
        end
    end
    -- the SOUL on the end of the lasso
    local path = self.heart_path
    if path and self.heart then
        local rec = T0 + self.clock
        local x, y = path[#path][2], path[#path][3]
        if rec <= path[1][1] then
            x, y = path[1][2], path[1][3]
        else
            for i = 1, #path - 1 do
                local a, b = path[i], path[i + 1]
                if rec <= b[1] then
                    local k = (rec - a[1]) / (b[1] - a[1])
                    x, y = a[2] + (b[2] - a[2]) * k, a[3] + (b[3] - a[3]) * k
                    break
                end
            end
        end
        self.heart:setPosition(x, y)
    end
    super.update(self)
end

--- "DRAW!" pops up in yellow above the SOUL.
function Finale:showDraw()
    local soul = Game.battle.soul
    Assets.playSound("sparkle_glock")
    Game.battle:addChild(PopText("DRAW!", soul.x - 27, 444, { 1, 0.95, 0.2 }, 18, 0.5))
end

--- The goo hit him in the face: SLAM! / POW! / KA-BLAM!. Whatever's flying fades away.
function Finale:headHit()
    self.hits = self.hits + 1
    self.gen = (self.gen or 0) + 1
    self.head:hit(self.hits)
    Assets.playSound("damage")
    Assets.playSound("bigcut", 0.8)
    Game.battle:shakeCamera(4)
    for _, b in ipairs(self.bullets) do
        if b.parent and not b:isRemoved() and not b.is_slime then
            b.collidable = false
            b:fadeOutAndRemove(0.3)
        end
    end
    local enemy = Game.battle.encounter.pete
    if enemy then enemy:addMercy(5) end
end

function Finale:onEnd()
    local battle = Game.battle
    battle.encounter.no_death = false
    if self.pan_restore then self.pan_restore() end
    if self.cover then self.cover:remove() end
    if self.head then self.head:remove() end
    if self.finale_stage and self.finale_stage.parent then self.finale_stage:remove() end
    if self.heart and self.heart.parent then self.heart:remove() end
    for _, b in ipairs(battle.party) do b.alpha = 1 end
    if battle.tension_bar then battle.tension_bar.visible = true end
    if self.arena then
        -- no box in the recording here either: no spinning box-goes-away effect
        self.arena.visible = false
        self.arena.onRemove = function() end
    end
    if self.pete then
        self.pete.visible = true
        self.pete:setAnimation("idle")
    end
    -- back to the battle through white
    local white = Rectangle(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
    white:setColor(1, 1, 1)
    white.layer = BATTLE_LAYERS["top"]
    battle:addChild(white)
    battle.timer:tween(0.6, white, { alpha = 0 }, "linear", function() white:remove() end)
    battle.encounter.finale_done = true
end

return Finale
