-- Turn 10: THE GRAND FINALE (part 4, 109.45-175.0). One long attack in four parts:
--  1. 109.5-113.6  Pete lassos Kris's SOUL, whirls it round and flings it up off the screen; it
--                  falls back down through a grey flash, a white screen and black ink splats.
--  2. 113.6-143.4  The stage: spotlights, cowboy Susie and Ralsei, karaoke lyrics. Green hat SOUL
--                  with the shield in the middle box; shots from every side (light blue -> red),
--                  gold cartridges circling in, YEE-HAW, a big green shell or two.
--  3. 143.4-170    "IM STEALING YOUR... SOUL": the box folds away, Pete's giant head. The hat SOUL
--                  slides along the bottom. Letters spiral out of the head, cartridges shoot up and
--                  rain back down. Catch the GREEN cartridge on the SOUL: it bounces back into his
--                  face. Three hits (SLAM! POW! KA-BLAM!) and the head goes dark.
--  4. 170-175      VB rises from below, white flash, back to the battle.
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

function Finale:init()
    super.init(self)
    self.time = -1
    self:setArenaSize(140, 140)
    self:setArenaPosition(CX, CY)
    self.hits = 0
    self.no_darken = true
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

--- The green lasso drawn between Pete's hand and the SOUL during the throw.
function Finale:drawRope()
    if not self.rope then return end
    local hx, hy = self.pete.x - 50, self.pete.y - 70
    love.graphics.setLineStyle("rough")
    love.graphics.setLineWidth(1)
    Draw.setColor(0.2, 0.75, 0.2, 1)
    love.graphics.line(hx, hy, self.heart.x, self.heart.y)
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
    Assets.playSound("whip_throw_only")
    self.rope = true
    waitUntil(109.8)
    self.timer:tween(0.15, self.cover, { alpha = 0.85 })
    waitUntil(110.15)
    -- (110.2) the party is gone and the SOUL is yanked over to him
    for _, b in ipairs(battle.party) do b.alpha = 0 end
    heart:slideTo(pete.x - 60, pete.y - 40, 0.2, "in-quad")
    waitUntil(110.15)
    -- whirled around him and up over his head
    local ang = math.pi
    local spin_t = 0
    while self.clock < at(110.4) do
        spin_t = spin_t + DT
        ang = ang + 14 * DT
        heart:setPosition(pete.x - 10 + math.cos(ang) * 60, pete.y - 60 + math.sin(ang) * 30)
        wait()
    end
    heart:slideTo(pete.x - 10, pete.y - 150, 0.3, "out-quad")
    -- (110.85-111.45) the view follows the SOUL up: Pete, the background and the HP row slide
    -- down out of the picture
    waitUntil(110.85)
    local pan = { y = 0 }
    local movers = { pete, battle.background, battle.battle_ui }
    local base = {}
    for i, o in ipairs(movers) do if o then base[i] = o.y end end
    self.timer:tween(0.6, pan, { y = 230 }, "in-quad")
    self.panning = true
    self.timer:during(0.6, function()
        if not self.panning then return end
        for i, o in ipairs(movers) do if o and base[i] then o.y = base[i] + pan.y end end
    end)
    self.pan_restore = function()
        self.panning = false
        for i, o in ipairs(movers) do if o and base[i] then o.y = base[i] end end
        self.pan_restore = nil
    end
    waitUntil(111.1)
    -- flung up off the screen; everything drops away
    self.rope = nil
    Assets.playSound("whip_crack_only")
    heart:slideTo(heart.x, -40, 0.3, "in-quad")
    self.cover.layer = BATTLE_LAYERS["above_ui"] - 1
    self.timer:tween(0.3, self.cover, { alpha = 1 })
    battle.tension_bar.visible = false
    waitUntil(111.5)
    pete.visible = false
    heart:setPosition(CX, -20)
    heart:slideTo(CX, 114, 0.13, "linear")
    waitUntil(111.75)
    heart:slideTo(CX, 240, 0.75, "out-quad")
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
    waitUntil(113.6)
    local stage = FinaleStage(113.6)
    battle:addChild(stage)
    self.stage = stage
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

    waitUntil(148.25)
    head.guns = 4
    self:showDraw()
    waitUntil(148.7)
    -- cycles of letters and cartridge rain until he's been hit three times
    local cycle = 0
    while self.hits < 3 do
        cycle = cycle + 1
        head:play("letters")
        self:spellOut()
        wait(1.0)
        self:spellOut(1.0)
        wait(1.1)
        head:play("shots")
        local before = self.hits
        self:cartridges(true)
        wait(1.0)
        self:cartridges(cycle >= 3)
        wait(1.1)
        head:play("letters")
        self:spellOut()
        local t = 0
        while t < 1.1 and self.hits == before do t = t + DT; wait() end
        if self.hits > before then
            wait(0.5)
            head:play("turn")
            if self.hits < 3 then self:showDraw() end
            wait(0.3)
        end
    end

    ------------------------------------------------------------------ 4. VB, white flash, back
    wait(0.5)
    head:play("dark")
    self.timer:tween(2.5, head, { darken = 0.6 })
    wait(3.3)
    head.vb_y = SCREEN_HEIGHT + 170
    Assets.playSound("sparkle_glock")
    self.timer:tween(2.4, head, { vb_y = 250 }, "out-quad")
    wait(2.9)
    head.white = 1
    Assets.playSound("bell")
    wait(1.6)
    self:setFinished()
end

function Finale:update()
    self.clock = (self.clock or 0) + DT
    super.update(self)
end

--- "DRAW!" pops up in yellow above the SOUL.
function Finale:showDraw()
    local soul = Game.battle.soul
    Game.battle:addChild(PopText("DRAW!", soul.x - 22, 360, { 1, 0.9, 0.2 }, 14, 0.5))
end

--- FRIEND INSIDE ME, spiralling out of the head.
function Finale:spellOut(offset)
    local word = { "F", "R", "I1", "E1", "N1", "D1", "I2", "N2", "S", "I3", "D2", "E2", "M", "E3" }
    local hx, hy = self.head:getCenter()
    for i, l in ipairs(word) do
        local a = (i - 1) / #word * math.pi * 2 + (offset or 0)
        self:spawnBullet("pete_spell", hx, hy - 40, l, a, (offset and -3 or 3))
    end
end

--- Five cartridges shoot up out of the head and rain back down around the SOUL; one may be green.
function Finale:cartridges(with_green)
    local hx, hy = self.head:getCenter()
    local sx = Game.battle.soul.x
    local slots = { -170, -85, 0, 85, 170 }
    local green_slot = with_green and MathUtils.randomInt(1, 6) or -1
    for i, off in ipairs(slots) do
        local dir = -math.pi / 2 + (i - 3) * 0.35
        local drop = MathUtils.clamp(sx + off, 70, 570)
        local b = self:spawnBullet("pete_rain", hx, hy - 60, dir, drop, i == green_slot)
        b.wave = self
    end
    Assets.playSound("bigcut", 0.6)
end

--- A green cartridge bounced back into his face.
function Finale:headHit(bullet)
    self.hits = self.hits + 1
    self.head:hit(self.hits)
    Assets.playSound("damage")
    Game.battle:shakeCamera(4)
    local enemy = Game.battle.encounter.pete
    if enemy then enemy:addMercy(5) end
end

function Finale:onEnd()
    local battle = Game.battle
    if self.pan_restore then self.pan_restore() end
    if self.cover then self.cover:remove() end
    if self.head then self.head:remove() end
    if self.stage and self.stage.parent then self.stage:remove() end
    if self.heart and self.heart.parent then self.heart:remove() end
    for _, b in ipairs(battle.party) do b.alpha = 1 end
    if battle.tension_bar then battle.tension_bar.visible = true end
    if self.arena then
        self.arena.visible = true
        self.arena.scale_x, self.arena.scale_y = 1, 1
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
