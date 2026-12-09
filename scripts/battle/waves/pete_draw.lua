-- Distract-turn attack "I'm a-givin' ya one second to draw a gun!" (part 3, 174.6-196.3), rebuilt
-- from the recording at 30 fps:
--  * the whole screen goes black for half a second, then a small box on the left with the green
--    cowboy-hat SOUL (Kris's HP icon gets the hat too); Pete in his dark ready stance behind a
--    white cut-out cowboy
--  * the "DRAW!" sign drops in on its chains; Pete and the cowboys draw. The cowboys fire white
--    shots (dodge them) and one fires a big GREEN shell: let it hit the SOUL and it bounces straight
--    back and knocks the whole tower over
--  * black again between rounds: 1 cowboy, then a tower of 3, then a tower of 6
--  * after the last one the sign turns into "STRIKE" and Pete raises his gun
local Draw_, super = Class(Wave)

local BOX_X, BOX_Y, BOX_SIZE = 158, 189, 136
local COWBOY_X = 349 -- top-left of every cut-out (2x)
local ROUNDS = {
    -- tops of the cut-outs (lowest one is drawn in front); seconds after the round starts that
    -- DRAW! drops; shots after DRAW!: {delay, cowboy, kind}
    { tops = { 112 }, draw = 3.3, shots = { { 0.34, 1, "green" } } },
    { tops = { 47, 101, 155 }, draw = 3.43,
      shots = { { 0.33, 1, "white" }, { 0.43, 2, "white" }, { 0.53, 3, "white" }, { 0.63, 2, "green" } } },
    { tops = { -76, -22, 32, 86, 140, 194 }, draw = 3.4,
      shots = { { 0.2, 1, "white" }, { 0.3, 2, "white" }, { 0.4, 3, "white" }, { 0.5, 4, "white" },
                { 0.6, 5, "white" }, { 0.7, 6, "white" }, { 0.8, 5, "green" } } },
}

-- When the attack comes round again: different towers, a different order of shots, a different
-- cowboy holding the green shell, and DRAW! drops a little sooner (seconds earlier per round).
local VARIANTS = {
    {
        { tops = { 101, 155 }, early = 0.35, shots = { { 0.25, 1, "white" }, { 0.45, 2, "green" } } },
        { tops = { -7, 47, 101, 155 }, early = 0.2,
          shots = { { 0.2, 4, "white" }, { 0.3, 3, "white" }, { 0.4, 2, "white" }, { 0.5, 1, "white" }, { 0.65, 1, "green" } } },
        { tops = { -22, 32, 86, 140, 194 }, early = 0.45,
          shots = { { 0.2, 1, "white" }, { 0.3, 3, "white" }, { 0.4, 5, "white" }, { 0.5, 2, "white" },
                    { 0.6, 4, "white" }, { 0.75, 3, "green" } } },
    },
    {
        -- the lone cowboy fakes you out with a white shot first
        { tops = { 112 }, early = 0.5, shots = { { 0.22, 1, "white" }, { 0.6, 1, "green" } } },
        { tops = { 47, 101, 155 }, early = 0.1,
          shots = { { 0.2, 2, "white" }, { 0.3, 2, "white" }, { 0.4, 1, "white" }, { 0.5, 3, "white" }, { 0.62, 3, "green" } } },
        { tops = { -76, -22, 32, 86, 140, 194 }, early = 0.3,
          shots = { { 0.15, 6, "white" }, { 0.25, 5, "white" }, { 0.35, 4, "white" }, { 0.45, 3, "white" },
                    { 0.55, 2, "white" }, { 0.65, 1, "white" }, { 0.8, 1, "green" } } },
    },
}

--- Repeat visits: new towers every time. Round one has one or two cut-outs, round two three or
--- four, round three five or six, stacked from a different height; they fire their white shots in
--- a new order, one of them (any of them) holds the green shell, and DRAW! drops a bit sooner or
--- later than you'd expect. Angrier Pete (PeteHeat): quicker shots and an extra one.
function Draw_:makeRounds()
    local rng = PeteRandom()
    local heat = PeteHeat()
    local out = {}
    for r = 1, 3 do
        local n = ({ 1, 3, 5 })[r] + rng:random(0, 1)
        -- (where the bottom one stands: taller towers have to start lower to fit on screen)
        local base = 112
        if n == 2 then base = ({ 112, 155 })[rng:random(1, 2)]
        elseif n <= 4 then base = ({ 155, 194 })[rng:random(1, 2)]
        elseif n >= 5 then base = 194 end
        local tops = {}
        for i = 1, n do tops[i] = base - 54 * (n - i) end
        local order = {}
        for i = 1, n do order[i] = i end
        for i = n, 2, -1 do
            local j = rng:random(1, i)
            order[i], order[j] = order[j], order[i]
        end
        local gap = 0.1 - heat * 0.015
        local shots = {}
        local t = 0.2 + rng:random() * 0.15
        for _, c in ipairs(order) do
            if not (n == 1 and rng:random() < 0.5) then
                table.insert(shots, { t, c, "white" })
                t = t + gap
            end
        end
        if heat > 0 then table.insert(shots, { t, order[1], "white" }); t = t + gap end
        table.insert(shots, { t + 0.05, rng:random(1, n), "green" })
        table.insert(out, { tops = tops, early = rng:random() * 0.5, shots = shots })
    end
    return out
end

function Draw_:init()
    super.init(self)
    self.time = -1
    self:setArenaSize(BOX_SIZE, BOX_SIZE)
    self:setArenaPosition(BOX_X, BOX_Y)
    -- black over everything (UI too) right away, so the box never visibly grows in
    self.black = Rectangle(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
    self.black:setColor(0, 0, 0)
    self.black.layer = BATTLE_LAYERS["top"] + 10
    Game.battle:addChild(self.black)
end

function Draw_:setBlack(on)
    self.black.visible = on
end

-- Fixed timeline (recording times, the speech bubble closes at 174.55 = Kristal's DEFENDINGBEGIN):
-- black 174.55-175.1; rounds start 175.1, 181.2, 187.7; DRAW! drops 178.4, 184.5, 191.0; black
-- between rounds 180.8-181.2 and 187.2-187.7; STRIKE 193.9, gun up 195.0, over at 196.3.
local T0 = 174.55
local ROUND_AT = { { 175.1, 178.4, 180.8 }, { 181.2, 184.5, 187.2 }, { 187.7, 191.0, nil } }
-- Pete stands further right for this attack (his gun hand reaches x 447 when he aims)
local PETE_DX = 122

function Draw_:onStart() end

function Draw_:onArenaEnter()
    local battle = Game.battle
    local soul = battle.soul
    if soul then
        soul:setColor(1, 1, 1)
        soul.sprite:setSprite("battle/soul_hat_green")
        soul.sprite:setScale(1.5)
        soul.sprite:setColor(1, 1, 1)
    end
    self:setHatIcon(true)

    self.pete = battle.encounter.pete
    self.pete_home = { self.pete.x, self.pete.y }
    self.pete.x = self.pete.x + PETE_DX
    self.pete:setAnimation("dark_ready")
    -- the music cuts out with the screen (174.55); each round opens on a showdown sting
    battle.encounter:stopMusic()
    self.cowboys = {}
    self.bits = {}
    self.sign = nil
    self.clock = 0
    -- the party is already gone when the screen comes back from black
    for _, b in ipairs(battle.party) do b.alpha = 0 end
    for _, c in ipairs(battle.children) do
        if c.party_fade then c.party_fade = 0 end
    end

    local rounds = ROUNDS
    local visit = PeteRound()
    if visit > 0 then rounds = self:makeRounds() end
    self.timer:script(function(wait)
        local function untilT(r) while self.clock < r - T0 do wait() end end
        for r, round in ipairs(rounds) do
            local times = { ROUND_AT[r][1], ROUND_AT[r][2] - (round.early or 0), ROUND_AT[r][3] }
            -- the showdown sting (cut from the recording: 174.8, 181.0, 187.45)
            untilT(times[1] - 0.27)
            Assets.playSound("petevb_showdown")
            untilT(times[1])
            self:setBlack(false)
            self:lineUp(round.tops)
            self.pete:setAnimation("dark_ready")
            untilT(times[2])
            self:dropSign(r)
            -- (DRAW! + 0.13) Pete drops into his crouch, gun out, and aims (dark_draw 4-6, r3 178.53-178.63);
            -- the cut-outs hold still until DRAW! + 0.2, then raise their guns together
            self.timer:after(0.13, function() self.pete:setAnimation("dark_draw") end)
            local first = math.huge
            for _, sh in ipairs(round.shots) do first = math.min(first, sh[1]) end
            self.timer:after(math.min(0.22, first - 0.1), function()
                for _, c in ipairs(self.cowboys) do
                    if c.state == "idle" then
                        c.state = "aim"
                        c:setAnimation({ "bullets/clone", 1 / 15, false, frames = { 10, 11 } })
                    end
                end
            end)
            -- the volley; the green shell gets another try if it was dodged (while there's time)
            self.knocked = false
            local t = 0
            local shots = TableUtils.copy(round.shots)
            local green_from = nil
            local stop = times[3] and (times[3] - T0 - 0.8) or (193.9 - T0 - 0.5)
            while not self.knocked and self.clock < stop do
                t = t + DT
                for i = #shots, 1, -1 do
                    if t >= shots[i][1] then
                        local sh = table.remove(shots, i)
                        self:fire(self.cowboys[sh[2]], sh[3])
                        if sh[3] == "green" then green_from = sh[2] end
                    end
                end
                if green_from and self.shell and self.shell:isRemoved() and not self.knocked then
                    self.shell = nil
                    table.insert(shots, { t + 0.6, green_from, "green" })
                end
                wait()
            end
            if times[3] then
                untilT(times[3])
                self:setBlack(true)
                self:clearRound()
            end
        end
        -- STRIKE (r3 193.78-196.1, 30 fps): the sign flips over to "STRIKE" while he holds his
        -- aim; at 194.83 he fires one shot up at it and swings the gun up (dark_shoot 4-9), the
        -- battle theme comes back (194.9, from 68.8 s); the shot hits the sign at 195.0 ("break2"),
        -- it flips back to DRAW! and is blown off the top while the chain links rain down; at 195.4
        -- he's crouched on his usual spot again
        untilT(193.75)
        if self.sign then self.sign:setSprite("battle/sign_flip") end
        Assets.playSound("impact")
        untilT(193.85)
        if self.sign then self.sign:setSprite("battle/sign_strike") self.sign:play(0.1, true) end
        untilT(194.8)
        self.pete:setAnimation("dark_shootup")
        Assets.playSound("bigcut", 0.8)
        self:shootSign()
        untilT(194.9)
        Game.battle.encounter:resumeBattleMusic(68.8)
        -- (195.13-195.35) he slides back over to his spot with the gun still up...
        untilT(195.13)
        if self.pete_home then self.pete:slideTo(self.pete_home[1], self.pete_home[2], 0.25) end
        -- ...and crouches (195.4)
        untilT(195.4)
        if self.pete_home then self.pete:setPosition(self.pete_home[1], self.pete_home[2]) end
        self.pete:setAnimation("dark")
        untilT(196.1)
        self:setFinished()
    end)
    return true
end

--- The cut-out cowboys for a round (lowest one drawn in front).
function Draw_:lineUp(tops)
    self.cowboys = {}
    for i, y in ipairs(tops) do
        local c = Sprite("bullets/clone_1", COWBOY_X, y)
        c:setScale(2)
        -- until they draw, their hand twitches over the holster (frames 1-9 over and over at
        -- 10 fps, as in the recording 175.2-178.4)
        c:setAnimation({ "bullets/clone", 1 / 10, true, frames = { 1, 2, 3, 4, 5, 6, 7, 8, 9 } })
        c.layer = BATTLE_LAYERS["below_bullets"] + i * 0.01
        c.state = "idle"
        Game.battle:addChild(c)
        table.insert(self.cowboys, c)
    end
end

function Draw_:clearRound()
    for _, c in ipairs(self.cowboys) do c:remove() end
    self.cowboys = {}
    if self.sign then self.sign:remove() self.sign = nil end
    self.pete:setAnimation("dark_ready")
end

-- What you hear after each DRAW! in the video (the sting and Pete's shot: r3 178.40, 184.50,
-- 191.00), cut from it. Each clip stops just before the bullet would reach you, so the bounce and
-- the cut-outs going over are the wave's own sounds and only play if they really happen.
local DRAW_CLIPS = { { "petevb_draw1", 0.70 }, { "petevb_draw2", 0.58 }, { "petevb_draw3", 0.49 } }

--- A sound, unless the round's recorded clip is playing (it has it already).
function Draw_:sfx(name, volume)
    if self.clip_until and self.clock < self.clip_until then return end
    Assets.playSound(name, volume)
end

function Draw_:dropSign(r)
    local clip = DRAW_CLIPS[r or 1]
    if clip then
        Assets.playSound(clip[1])
        self.clip_until = self.clock + clip[2]
    end
    local sign = Sprite("battle/sign_draw", 269, -98)
    sign:setScale(2)
    sign:play(0.1, true)
    sign.layer = BATTLE_LAYERS["above_bullets"]
    Game.battle:addChild(sign)
    sign:slideTo(269, -2, 0.27, "out-quad")
    self:sfx("locker")
    self.sign = sign
end

--- One cowboy fires: white shot (dodge it) or the big green shell (let it hit you).
function Draw_:fire(c, kind)
    if not c or c.state == "knocked" then return end
    local mx, my = c.x + 20, c.y + 86
    local soul = Game.battle.soul
    local dir = MathUtils.angle(mx, my, soul.x, soul.y)
    if kind == "green" then
        -- fire, then the gun kicks up and back (r3 178.8-179.2: ~0.1 s a frame)
        c:setAnimation({ "bullets/clone", 1 / 10, false, frames = { 17, 18, 19, 20, 21 } })
        local shell = self:spawnBullet("pete_drawshell", mx - 30, my, dir, 12)
        shell.wave = self
        self.shell = shell
        self:sfx("bigcut")
    else
        c:setAnimation({ "bullets/clone", 1 / 12, false, frames = { 12, 13, 14, 15, 16 } })
        local b = self:spawnBullet("pete_shot", mx - 10, my, dir, 10, "white")
        b.destroy_on_hit = false
        self:sfx("bigcut", 0.5)
    end
    c.state = "fired"
end

--- The green shell bounced off the SOUL: a green flash on the SOUL.
function Draw_:onShellBounce(shell)
    local soul = Game.battle.soul
    local ring = Sprite("battle/soul_hat_green", soul.x, soul.y)
    ring:setOrigin(0.5, 0.5)
    ring:setScale(1.5)
    ring:setColor(0.2, 0.6, 0.2)
    ring.layer = BATTLE_LAYERS["soul"] - 1
    Game.battle:addChild(ring)
    ring:slideTo(soul.x, soul.y, 0.15)
    self.timer:tween(0.15, ring, { scale_x = 2.1, scale_y = 2.1, alpha = 0 }, "linear", function() ring:remove() end)
end

function Draw_:update()
    super.update(self)
    self.clock = (self.clock or 0) + DT
    for _, c in ipairs(self.cowboys or {}) do
        if c.falling and c.physics.speed_y > 0 then c.physics.gravity = 2.8 end
    end
    -- his last shot reaches the STRIKE sign
    local shot = self.sign_shot
    if shot and not shot:isRemoved() and self.sign and shot.y <= self.sign.y + 92 then
        shot:remove()
        self.sign_shot = nil
        self:breakSign()
    end
    -- the bounced shell reaches the cut-outs: they all go flying
    local s = self.shell
    if s and not s:isRemoved() and s.reflected and not self.knocked and s.x >= 400 then
        self.knocked = true
        s:burst()
        Game.battle:shakeCamera(3)
        self:sfx("damage")
        for i, c in ipairs(self.cowboys) do
            c.state = "knocked"
            c:setAnimation({ "bullets/clone", 0.08, true, frames = { 22, 23 } })
            -- they all flip up and come back down off the bottom right, tumbling (r3 179.5-180.4,
            -- 185.9-186.6, 192.6-193.4): up ~70 px, a short hang, then a fast drop
            -- (r3 30 fps: the lone one's top goes 135 -> 28 in 0.4 s, then falls 145 px in 0.35 s)
            -- (the towers scatter faster: up over the top right and off the right edge, all gone
            -- within ~0.6 s, r3 185.9-186.5 and 192.6-193.3)
            if #self.cowboys == 1 then
                c.physics.speed_x = 6.5
                c.physics.speed_y = -18
            else
                c.physics.speed_x = 13 + (#self.cowboys - i) * 1.5
                c.physics.speed_y = -20 - (#self.cowboys - i) * 1.0
            end
            c.physics.gravity = 1.5
            c.falling = true
            c.graphics.spin = 0.04
        end
    end
end

--- His last shot (194.83): a white bullet out of the barrel, up-left into the sign
--- (r3 194.87 at 414,158; 194.93 at 361,114; on the sign's bottom-right corner at 195.0).
function Draw_:shootSign()
    local pete = self.pete
    -- the muzzle in dark_draw_6 / dark_shoot_4 is at pixel (14, 46)
    local mx, my = pete.sprite:localToScreenPos(14, 46)
    local tx, ty = 340, 92
    if self.sign then tx, ty = self.sign.x + 70, self.sign.y + 92 end
    local dir = MathUtils.angle(mx, my, tx, ty)
    local b = Sprite("bullets/small_shot_side", mx, my)
    b:setOrigin(0.5, 0.5)
    b:setScale(2)
    b.rotation = dir + math.pi
    b.physics.direction = dir
    b.physics.speed = MathUtils.dist(mx, my, tx, ty) / 5
    b.layer = BATTLE_LAYERS["above_bullets"]
    Game.battle:addChild(b)
    self.sign_shot = b
end

--- The shot hits the sign: it is knocked off the top of the screen, still STRIKE
--- (gone by 195.15) and bits of chain fall down past the box (195.07-195.35).
function Draw_:breakSign()
    local sign = self.sign
    if not sign then return end
    Assets.playSound("break2")
    -- (r3 195.0: it stays STRIKE and is just blown up off the screen; it doesn't turn again)
    sign:stop()
    sign:setOrigin(0.5, 1)
    sign.x, sign.y = sign.x + sign.width, sign.y + sign.height * 2
    sign.physics.speed_y = -26
    sign.physics.speed_x = -2
    -- the bits of sign (sheet: the four little pieces next to STRIKE) rain down past the box
    local cx, cy = sign.x, sign.y - 40
    for i = 1, 6 do
        local bit = Sprite("battle/sign_bit_" .. ((i - 1) % 4 + 1), cx - 40 + love.math.random(0, 80), cy - 60 + love.math.random(0, 80))
        bit:setOrigin(0.5, 0.5)
        bit:setScale(2)
        bit.rotation = love.math.random() * math.pi * 2
        bit.graphics.spin = (love.math.random() - 0.5) * 0.4
        bit.physics.speed_x = love.math.random(-15, 15) / 10
        bit.physics.speed_y = love.math.random(2, 6)
        bit.physics.gravity = 1.3
        bit.layer = BATTLE_LAYERS["above_bullets"]
        Game.battle:addChild(bit)
        table.insert(self.bits, bit)
    end
    self.timer:after(0.15, function()
        if self.sign then self.sign:remove() self.sign = nil end
    end)
end

function Draw_:setHatIcon(on)
    local ui = Game.battle.battle_ui
    local box = ui and ui.action_boxes and ui.action_boxes[1]
    if not box then return end
    if on then
        box:setHeadIcon("head_cowboy")
        box.head_sprite:setOriginExact(4, 4)
    else
        box:resetHeadIcon()
        box.head_sprite:setOriginExact(0, 0)
    end
end

function Draw_:onEnd()
    self:setHatIcon(false)
    if self.black then self.black:remove() end
    for _, c in ipairs(self.cowboys or {}) do c:remove() end
    if self.sign then self.sign:remove() end
    if self.sign_shot then self.sign_shot:remove() end
    for _, b in ipairs(self.bits or {}) do b:remove() end
    local soul = Game.battle.soul
    if soul and soul.sprite then
        soul.sprite:setSprite("player/heart_dodge")
        soul.sprite:setScale(1)
    end
    local arena = Game.battle.arena
    if arena then
        local cx, cy = arena:getCenter()
        Game.battle:addChild(ArenaSpin(cx, cy, BOX_SIZE, true))
    end
    if self.pete then
        if self.pete_home then self.pete:setPosition(self.pete_home[1], self.pete_home[2]) end
        self.pete:setAnimation("idle")
    end
end

return Draw_
