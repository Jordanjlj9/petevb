-- battle HUD layout from the video (see the BattleUI hooks below)
HUD_DROP, HUD_TEXT_DROP, MENU_PITCH = 18, 12, 26

-- Weird route songs (assets/music/weird/), by where they play: the real songs, as files the
-- user supplied. The three the video doesn't name (hall, backstage, toriel) are, until the user
-- finds them, the music cut from the recording where nothing else plays (looped). A song whose
-- file isn't there leaves that part silent instead.
WEIRD_SONGS = {
    hall      = "weird/hall",                  -- Tenna's hall (no label; from the recording, 9.75-15.45)
    mimiquin  = "weird/berdly_snowgrave",      -- Toby Fox, Berdly Battle (Snowgrave Route)
    backstage = "weird/backstage",             -- Tenna panicking (no label; from the recording)
    toriel    = "weird/toriel",                -- Toriel's goodbye (no label; from the recording)
    wrecked   = "weird/glowing_snow",          -- Toby Fox, Glowing Snow
    pete      = "pete_battle",                 -- ShadowKristal, FRIEND INSIDE ME Last Rodeo Mix
                                               -- (the normal route's battle music)
    vb        = "weird/enemy_inside_me",       -- SaGa!, ENEMY INSIDE ME
    flashback = "weird/flashback",             -- Toby Fox, Flashback (Excerpt)
    eggmen    = "weird/eggmen_on_parade",      -- PooterStapot, Eggmen On Parade
    ballad    = "weird/ballad_of_the_voice",   -- PooterStapot, The Ballad Of The Voice
    susie     = "weird/unwanted_malice",       -- SaGa!, DEFERNULL - UNWANTED MALICE (VS Susie)
}

--- The asset id of a weird route song, or nil if its file isn't in yet.
function weirdSong(key)
    local id = WEIRD_SONGS[key] or key
    if Assets.getMusicPath(id) then return id end
    return nil
end

--- Plays a weird route song on the world's music (or stops the music if it isn't in yet).
function playWeirdSong(key, volume)
    local music = Game.world and Game.world.music
    if not music then return end
    local id = weirdSong(key)
    if id then
        if music.current ~= id or not music:isPlaying() then music:play(id, volume or 1, 1) end
    else
        music:stop()
    end
end

function Mod:init()
    -- The Grand Finale is a final attack: like every final attack (bar the Roaring Knight's), it
    -- can't kill. Each hit takes a slice of the member's max HP (10%), never their last point.
    Utils.hook(PartyBattler, "hurt", function(orig, battler, amount, exact, color, options)
        local finale = false
        for _, w in ipairs(Game.battle and Game.battle.waves or {}) do
            if w.id == "pete_finale" or w.finale_nonlethal then finale = true end
        end
        -- (weird route, Mimiquin: it only ever brings Kris down, never out)
        local enc = Game.battle and Game.battle.encounter
        if enc and (enc.id == "weird_mimiquin" or enc.id == "weird_vb") and amount and amount > 0 then
            amount = math.min(amount, math.max(0, battler.chara:getHealth() - 1))
            if amount <= 0 then return end
            exact = true
        end
        if finale and amount and amount > 0 then
            local hp, max_hp = battler.chara:getHealth(), battler.chara:getStat("health")
            amount = math.max(1, math.floor(max_hp * 0.1 + 0.5))
            amount = math.min(amount, math.max(0, hp - 1))
            if amount <= 0 then return end
            exact = true
        end
        return orig(battler, amount, exact, color, options)
    end)
    -- The battle box text in the video is the proportional font (narrow spaces, "* " a full
    -- 32 px like the mono one), not Kristal's default mono font, which made long lines spill
    -- past the box. main_battle is main.ttf with those two widths changed.
    -- The TP number and % are white with a black outline in the video; plain white vanished
    -- against the white desert.
    Utils.hook(TensionBar, "drawText", function(orig, bar)
        local lg = love.graphics
        local p = lg.print
        lg.print = function(s, x, y, ...)
            local r, g, b, a = lg.getColor()
            lg.setColor(0, 0, 0, a)
            for _, o in ipairs({ { -2, 0 }, { 2, 0 }, { 0, -2 }, { 0, 2 }, { -2, -2 }, { 2, -2 }, { -2, 2 }, { 2, 2 } }) do
                p(s, x + o[1], y + o[2], ...)
            end
            lg.setColor(r, g, b, a)
            return p(s, x, y, ...)
        end
        local ok, err = pcall(orig, bar)
        lg.print = p
        if not ok then error(err, 0) end
    end)
    -- (the overworld textbox uses the same font, at the mono font's line spacing)
    Utils.hook(Textbox, "init", function(orig, box, x, y, w, h, font, size, battle_box, ...)
        if not font and not battle_box then font = "main_world" end
        return orig(box, x, y, w, h, font, size, battle_box, ...)
    end)
    Utils.hook(BattleUI, "init", function(orig, ui, ...)
        orig(ui, ...)
        local t = ui.encounter_text
        if t then
            t.default_font = "main_battle"
            t:setFont()
        end
        -- (the text sits 12 px lower in the video, inside the lower HUD below)
        for _, o in ipairs({ ui.encounter_text, ui.choice_box, ui.short_act_text_1, ui.short_act_text_2, ui.short_act_text_3 }) do
            if o then o.y = o.y + HUD_TEXT_DROP end
        end
        -- (a portrait stays where it was, and its line starts 31 px further left, at x 115)
        if t then
            t.face_y = t.face_y - HUD_TEXT_DROP
            t.face.y = t.face_y
            local utb = t.updateTextBounds
            t.updateTextBounds = function(box)
                utb(box)
                if box.face.texture then
                    box.text.x = box.text_x + 85
                    box.text.width = box.width - 85 + box.wrap_add_w
                end
            end
        end
    end)
    -- The video's battle HUD rests 18 px lower than Kristal's (top edge at 343, not 325), so
    -- the party's speech bubbles have room above it: a four-line bubble from Ralsei ran down
    -- behind the HUD here and lost its last line.
    Utils.hook(BattleUI, "getTransitionBounds", function(orig, ui)
        local lower, upper = orig(ui)
        return lower, upper + HUD_DROP
    end)
    -- (with all three attacking, the third timing bar wouldn't fit under it: it rises the 18 px
    -- back up for that and settles again after)
    Utils.hook(BattleUI, "update", function(orig, ui)
        orig(ui)
        if ui.animation_done and ui.shown and not ui.animate_out then
            local _, upper = ui:getTransitionBounds()
            local want = upper
            if ui.attacking then
                for _, box in ipairs(ui.attack_boxes or {}) do
                    if (box.index or 0) >= 3 then want = upper - HUD_DROP end
                end
            end
            ui.y = MathUtils.approach(ui.y, want, 3 * DTMULT)
        end
    end)
    -- ...and its menus are packed tighter to fit: rows 26 px apart instead of 30.
    Utils.hook(BattleUI, "drawState", function(orig, ui)
        local function ry(y) return (y and y > 50) and (50 + (y - 50) * MENU_PITCH / 30) or y end
        local lg = love.graphics
        -- (Draw.draw goes through love.graphics.draw)
        local p, pf, r, gd = lg.print, lg.printf, lg.rectangle, lg.draw
        lg.print = function(s, x, y, ...) return p(s, x, ry(y), ...) end
        lg.printf = function(s, x, y, ...) return pf(s, x, ry(y), ...) end
        lg.rectangle = function(m, x, y, ...) return r(m, x, ry(y), ...) end
        lg.draw = function(tex, a, b, c, ...)
            if type(a) == "userdata" then return gd(tex, a, b, ry(c), ...) end
            return gd(tex, a, ry(b), c, ...)
        end
        local ok, err = pcall(orig, ui)
        lg.print, lg.printf, lg.rectangle, lg.draw = p, pf, r, gd
        if not ok then error(err, 0) end
    end)
    -- Speech bubbles sized themselves a couple of letters too narrow, so the end of a long first
    -- row spilled out past the edge ("I'm a-givin' ya"). Size them from the text as it's drawn.
    Utils.hook(SpeechBubble, "updateSize", function(orig, bubble)
        orig(bubble)
        local t = bubble.text
        if not bubble.auto or not t or type(t.text) ~= "string" then return end
        -- (the actor's font goes on the front of the text as a [font:] tag)
        local fname, fsize = t.text:match("%[font:([^,%]]+),?(%d*)%]")
        fname = fname or t.font
        fsize = tonumber(fsize) or (fname == t.font and t.font_size or nil)
        local ok, font = pcall(Assets.getFont, fname, fsize)
        if not ok or not font then return end
        local ok2, scale = pcall(Assets.getFontScale, fname, fsize)
        local fscale = ok2 and scale or 1
        local plain = t.text:gsub("%[[^%]]*%]", "")
        local w = 0
        for row in (plain .. "\n"):gmatch("([^\n]*)\n") do
            w = math.max(w, font:getWidth(row) * fscale)
        end
        if w > bubble.text_width then
            bubble.width = bubble.width + (w - bubble.text_width)
            bubble.text_width = w
        end
    end)
    Mod.logger = Logger("Pete n VB", ConsoleFormats.GREEN)
    Mod.logger:info("Loaded " .. self.info.name .. "!")
    Mod:keepRealTime()
    -- Pete's attacks don't vanish when they hit you (the boot, the horse, the cowboys, the shots...):
    -- they keep going like in the video, and the usual invincibility frames stop repeat hits.
    Utils.hook(Bullet, "init", function(orig, bullet, ...)
        orig(bullet, ...)
        bullet.destroy_on_hit = false
    end)
    Mod:hookSpeechBubbles()
    Mod:hookSetProps()
    -- Mash [Z] through the cylinder and Pete gets angry: his bullets hit a quarter harder per
    -- level of "heat" (see PeteHeat / CylinderQTE)
    Utils.hook(Bullet, "getDamage", function(orig, bullet)
        local dmg = orig(bullet)
        local heat = PeteHeat()
        if heat > 0 and dmg > 0 then dmg = math.floor(dmg * (1 + 0.25 * heat) + 0.5) end
        return dmg
    end)
    -- Like the ShadowCrystal fights, the Grand Finale can't kill you: you're left on 1 HP.
    Utils.hook(PartyBattler, "removeHealth", function(orig, battler, amount, swoon)
        local enc = Game.battle and Game.battle.encounter
        if enc and enc.no_death then
            local hp = battler.chara:getHealth()
            amount = math.max(0, math.min(amount, hp - 1))
            battler.chara:setHealth(hp - amount)
            return
        end
        return orig(battler, amount, swoon)
    end)
end

--- Everything in the fight is timed to the music, which plays in real time. Kristal's fixed-step
--- loop simply drops frames on a slow device (a phone, the web version), so the game would fall
--- behind the music and sounds like the shield's bell would land early or late depending on the
--- device. This makes every update step as long as the real time that passed (up to 1/15 s), so
--- the game keeps up with the clock however fast or slow it runs.
function Mod:keepRealTime()
    if Mod.real_time_hooked then return end
    Mod.real_time_hooked = true
    local orig = love.update
    local last
    love.update = function(dt)
        local now = love.timer.getTime()
        if last and not FAST_FORWARD then
            local real = now - last
            if real > dt then dt = math.min(real, 1 / 15) end
        end
        last = now
        return orig(dt)
    end
end

-- Speech bubbles the way the fan game draws them: a white box with a black outline (so it shows
-- on the white battle background) and a little tail, always the same size (134x88) whatever is
-- said. Pete's tail points right at him; the party's point left at whoever's talking.
local BUB_W, BUB_H, BUB_TAIL = 134, 88, 22
--- The big cactus on the left of Pete's set and the tumbleweed in the middle are props standing
--- on the floor: whoever walks or lies behind them is hidden by them (the recording: Pete's glove
--- goes behind the tumbleweed when he falls, r4 216). They're cut out of the set picture and drawn
--- as objects sorted by where they stand.
local SET_PROPS = {
    -- { sprite, left x, bottom y (where it stands) }
    { "props/cactus_big", 0, 480 },
    { "props/tumbleweed", 316, 322 },
}

function Mod:hookSetProps()
    Utils.hook(World, "setupMap", function(orig, world, ...)
        orig(world, ...)
        if world.map and world.map.id == "pete_set" then
            for _, p in ipairs(SET_PROPS) do
                local spr = Sprite(p[1], p[2], p[3])
                spr:setOrigin(0, 1)
                world:spawnObject(spr, "objects")
            end
        end
    end)
end

function Mod:hookSpeechBubbles()
    local function placeText(bubble)
        bubble.text.x = (bubble.right and BUB_TAIL or 0) + 7
        bubble.text.y = 7
        bubble.text.line_offset = -2
    end
    -- drawn over the TP bar (the bundle's lines in the last scene overlap it, like the video)
    Utils.hook(SpeechBubble, "init", function(orig, bubble, ...)
        orig(bubble, ...)
        if Game.battle and BATTLE_LAYERS then bubble.layer = BATTLE_LAYERS["above_tension_bar"] end
    end)
    Utils.hook(SpeechBubble, "setStyle", function(orig, bubble, style)
        orig(bubble, style)
        placeText(bubble)
    end)
    Utils.hook(SpeechBubble, "setRight", function(orig, bubble, right)
        orig(bubble, right)
        placeText(bubble)
    end)
    Utils.hook(SpeechBubble, "updateSize", function(orig, bubble)
        bubble.width, bubble.height = BUB_W + BUB_TAIL, BUB_H
    end)
    Utils.hook(SpeechBubble, "draw", function(orig, bubble)
        local r = bubble.right
        local bx = r and BUB_TAIL or 0
        local edge = r and (bx + 1) or (BUB_W - 1)       -- where the tail leaves the box
        local inside = r and (bx + 5) or (BUB_W - 5)
        local tip = r and 0 or (BUB_W + BUB_TAIL)
        love.graphics.setLineStyle("rough")
        love.graphics.setLineWidth(2)
        Draw.setColor(1, 1, 1, 1)
        love.graphics.rectangle("fill", bx, 0, BUB_W, BUB_H, 7, 7)
        Draw.setColor(0, 0, 0, 1)
        love.graphics.rectangle("line", bx + 1, 1, BUB_W - 2, BUB_H - 2, 7, 7)
        Draw.setColor(1, 1, 1, 1)
        love.graphics.polygon("fill", { inside, 41, tip, 53, tip, 55, inside, 60 })
        Draw.setColor(0, 0, 0, 1)
        love.graphics.line(edge, 41, tip, 52, tip, 56, edge, 60)
        love.graphics.setLineWidth(1)
        Draw.setColor(1, 1, 1, 1)
        Object.draw(bubble)
    end)
end

--- How many times the distract-turn attacks have already come round (0 the first time, like the
--- recordings). The attacks use it to switch up their patterns when they repeat.
function PeteRound()
    local enc = Game.battle and Game.battle.encounter
    local round = (enc and enc.wave_round) or 0
    -- once he's angry (mashing through the cylinder) even the first time round is a new pattern
    if round == 0 and enc and (enc.heat or 0) > 0 then round = 1 end
    return round
end

--- A fresh random generator for one visit of an attack, so when an attack comes round again its
--- pattern is new every time (never just the first one mirrored).
function PeteRandom()
    local seed = os.time() * 1000 + math.floor((love.timer.getTime() * 1000) % 1000)
    local rng = love.math.newRandomGenerator(seed)
    rng:random(); rng:random()
    return rng
end

--- How hard the attacks hit back: 0 normally. Spamming [Z] through the cylinder QTE raises it
--- (see CylinderQTE): the attacks after that get busier, faster and hurt more.
function PeteHeat()
    local enc = Game.battle and Game.battle.encounter
    return (enc and enc.heat) or 0
end

--- Shared by the shield attacks: a shot that starts light blue at the screen edge in direction
--- `from` (radians, as seen from the SOUL) and flies at the point (cx, cy), turning red up close.
--- `bottom` is where shots from below come in (the HP row covers the screen under 330 normally;
--- the Grand Finale's stage has no HP row, so they come up from ~410 there).
function PeteFireAt(wave, cx, cy, from, speed, bottom)
    local dx, dy = math.cos(from), math.sin(from)
    -- distance from (cx, cy) to the screen edge along that direction, plus a little
    local tx = dx > 0.01 and (SCREEN_WIDTH + 10 - cx) / dx or (dx < -0.01 and (-10 - cx) / dx or math.huge)
    local ty = dy > 0.01 and ((bottom or (SCREEN_HEIGHT - 140)) - cy) / dy or (dy < -0.01 and (-10 - cy) / dy or math.huge)
    local d = math.min(tx, ty)
    return wave:spawnBullet("pete_shot", cx + dx * d, cy + dy * d, from + math.pi, speed or 16, "auto", true)
end

---------------------------------------------------------------------------
-- Pete's voice. In the recordings he doesn't blip per letter: a steady buzzing tone plays while
-- his text types out and stops the moment it's done (or pauses). That tone is a clean stretch of
-- it cut from the recording (r1 142.95-144.15, between music), looped.
---------------------------------------------------------------------------
-- (how long after the last letter's sound the tone keeps going: covers spaces and punctuation,
-- which make no sound, but not a [wait] or the end of the line)
PETE_VOICE_HOLD = 0.11

-- Voices cut from the videos: each is a short loop of the character's own talking sound, played
-- while their text types and stopped when it stops (Pete from the normal route's video; Tenna and
-- Toriel from the weird route's).
VOICE_LOOPS = {
    pete   = { "voice_pete_loop", 0.75 },
    tenna  = { "voice_tenna_loop", 0.7 },
    toriel_w = { "voice_toriel_loop", 0.75 },
    vb     = { "voice_vb_loop", 0.75 },       -- (weird video 366.65-368.0, his lines in the dark)
}

function Mod:onTextSound(sound, node, state)
    if sound == "pete_stupid" then
        -- (the intro's "S T U P I D": a blip per letter instead of the hum)
        Assets.stopAndPlaySound("voice_pete_stupid", 0.9)
        return true
    end
    local v = VOICE_LOOPS[sound]
    if not v then return end
    Mod.voices = Mod.voices or {}
    local src = Mod.voices[sound]
    if not src then
        src = Assets.newSound(v[1])
        src:setLooping(true)
        src:setVolume(v[2])
        Mod.voices[sound] = src
    end
    -- (one voice at a time)
    for name, other in pairs(Mod.voices) do
        if name ~= sound and other:isPlaying() then other:stop() end
    end
    Mod.voice_until = Mod.voice_until or {}
    Mod.voice_until[sound] = love.timer.getTime() + PETE_VOICE_HOLD
    if not src:isPlaying() then src:play() end
    return true
end

function Mod:postUpdate()
    for name, src in pairs(Mod.voices or {}) do
        if src:isPlaying() then
            local typing = Mod.voice_until[name] and love.timer.getTime() < Mod.voice_until[name]
            -- (the game's paused, or nothing's on screen typing any more)
            if not typing or OVERLAY_OPEN then
                src:stop()
            end
        end
    end
end

-- HP the party has in the video (KRIS 150, SUSIE 170, RALSEI 130)
local PARTY_HP = { kris = 150, susie = 170, ralsei = 130 }

function Mod:postInit(new_file)
    if new_file then
        for id, hp in pairs(PARTY_HP) do
            local chara = Game:getPartyMember(id)
            if chara then
                chara.stats.health = hp
                chara.health = hp
            end
        end
    end
    -- The title menu first (play the fight / attack practice); "Play the fight" goes into the
    -- intro the first time a save is started.
    Mod:startGame(new_file)
end

function Mod:startGame(new_file)
    if PETE_NO_MENU then
        if new_file or not Game:getFlag("petevb_intro_done", false) then
            Game.world:startCutscene("pete_intro", "start")
        end
        return
    end
    Game.world:startCutscene("pete_menu", "start")
end
