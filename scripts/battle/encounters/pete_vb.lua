-- The Pete n VB fight, scripted turn by turn from the fight recording.
--
-- Turn 1  "* Bullseye!"                    -> Ralsei/Pete talk -> "Lock and loaded." (green SOUL + shield)
-- Turn 2  "* The lack of color..."         -> Susie/Pete/Ralsei argue -> "IT'S MY BOOT!" (boot attack)
-- Turn 3  "* Pete suplexes a ... cactus"   -> Ralsei pleads, Pete reloads -> "holes into ya!" (riders + crosshair)
-- Turn 4  Susie's idea: "Empty Cylinder" (QTE), Ralsei learns it, Kris gets "Distract".
-- Turns 4-8 ("distract turns", table DTURNS below): Kris distracts, Susie and Ralsei each empty the
--         cylinder (Pete reacts before each), Pete's comeback, then his attack:
--         VB's "YEEEE-HAW", the marionette horse, "make some noise", the quick-draw.
-- From turn 4 on the six attack turns repeat in order until Pete's MERCY is about to reach 100
-- (90% or more after the party's actions); then he stands up and the Grand Finale starts.
local PeteVB, super = Class(Encounter)

function PeteVB:init()
    super.init(self)

    self.text = "* Bullseye!"

    -- Battle theme, cut from the provided recording (one seamless loop)
    self.music = "pete_battle"

    self.background = true
    self.default_xactions = false

    self.pete = self:addEnemy("pete_vb", 449, 280)

    self.pending_cutscene = nil
    self.cylinder_unlocked = false
    self.empty_this_turn = false

    -- Attack practice (from the title menu): only the chosen attack, every turn, and you can't
    -- lose. ACT > "Stop practice" goes back to the menu.
    self.practice = PETE_PRACTICE
    if self.practice then
        self.text = "* Practice: " .. self.practice.name .. "!"
        self.cylinder_unlocked = true
        self.no_death = true
        self.practice_round = 0
        self.pete:registerAct("Stop practice", "Back to\nthe menu")
    end
end

function PeteVB:createBackground()
    local bg = PeteBattleBG()
    Game.battle:addChild(bg)
    return bg
end

-- Where the party stands, measured from the recordings (sprite top-left matched against Kristal's
-- own battle sprites): Kris (82,124), Susie (36,182), Ralsei (82,246) - lower and tighter than
-- Kristal's default spacing.
local PARTY_SHIFT = { { 8, 74 }, { -6, 52 }, { 12, 28 } }

function PeteVB:getPartyPosition(index)
    local x, y = super.getPartyPosition(self, index)
    local s = PARTY_SHIFT[index]
    if s and #Game.battle.party == 3 then x, y = x + s[1], y + s[2] end
    return x, y
end

-- The first turn can't start before the "Bullseye!" reel has played (9.5-10.13 s), like the video:
-- if the actions are picked sooner, they go through as soon as the desert set is up.
RALSEI_PLEAD = { -19, 11 } -- (placed by test render against the video, 261.5)

local function holdUntilReel(enc, battle)
    local orig = battle.processCharacterActions
    battle.processCharacterActions = function(b, ...)
        local bg = b.background
        if bg and bg.t and bg.t < 10.13 then
            enc.held_actions = true
            return
        end
        return orig(b, ...)
    end
end

--- Coming from the intro the party is already in battle stance when the battle fades in from
--- white (Susie's axe swing was the silhouette's): no second intro animation, and none of the
--- intro's clank (the intro's own sound clip already had it).
function PeteVB:onBattleStart()
    if Mod.pete_white_in then
        Assets.stopSound("impact")
        Assets.stopSound("weaponpull_fast")
        for _, battler in ipairs(Game.battle.party) do
            battler:setAnimation("battle/idle")
        end
    end
end

function PeteVB:createBattleDarkener()
    return Game.battle:addChild(PeteDarkener())
end

function PeteVB:onBattleInit()
    if self.practice then
        -- straight onto the desert set: no silhouettes, no "Bullseye!" reel
        local bg = Game.battle.background
        if bg and bg.t then bg.t = 9 end
    end
    holdUntilReel(self, Game.battle)
    -- the TP bar in the video is drawn ~15% bigger and lower (bar x 50-70, y 65-277)
    local tp = Game.battle.tension_bar
    if tp then
        tp:setScale(1.15)
        tp:setOriginExact(-7.4, -15.7)
    end
    Game.battle:registerXAction("susie", "Reason", "What am I\nsupposed\nto say??")
    Game.battle:registerXAction("ralsei", "Reason", "It's not\ntoo late\njust yet.")
end

---------------------------------------------------------------------------
-- Turn flow
---------------------------------------------------------------------------

function PeteVB:getEncounterText()
    if self.practice then
        return "* Practicing \"" .. self.practice.name .. "\".\n* ACT > Stop practice to go back."
    end
    local turn = Game.battle.turn_count
    if turn == 2 then
        return "* The lack of color gives you a headache."
    elseif turn == 3 then
        return "* Pete suplexes a comically large\ncactus out of anger."
    end
    -- as his MERCY goes up, he starts to come apart (each shown once, new text)
    local m = self.pete.mercy
    self.mercy_seen = self.mercy_seen or {}
    for _, ms in ipairs(PETE_MERCY_TEXT) do
        if m >= ms[1] and m < 78 and not self.mercy_seen[ms[1]] then
            self.mercy_seen[ms[1]] = true
            return ms[2]
        end
    end
    if self.cylinder_unlocked and self.pete.mercy >= 78 then
        -- one more good turn and he's out of patience (the turn before the finale in the video)
        return "* Destiny awaits."
    end
    local d, round = self:getDTurn()
    if d then
        if round and round > 0 and d.flavor2 then
            return d.flavor2[((round - 1) % #d.flavor2) + 1]
        end
        return d.flavor
    end
    return "* The air crackles with freedom."
end

--- What everyone picked this turn (for Pete's reactions).
function PeteVB:onActionsStart()
    self.turn_log = {}
    for _, action in pairs(Game.battle.character_actions or {}) do
        if type(action) == "table" then
            local battler = Game.battle.party[action.character_id]
            table.insert(self.turn_log, {
                kind = action.action,
                name = action.name or (action.data and action.data.name),
                who = battler and battler.chara.id,
            })
        end
    end
end

--- Did anyone pick `kind` (and `name`, if given) this turn?
function PeteVB:did(kind, name)
    for _, a in ipairs(self.turn_log or {}) do
        if a.kind == kind and (not name or (a.name and a.name:lower():find(name:lower(), 1, true))) then
            return a
        end
    end
end

function PeteVB:onTurnStart()
    -- Make sure Pete is back to normal after an attack
    self.pete:setAnimation("idle")
    self.pete:setColor(1, 1, 1)
    self.empty_this_turn = false
    self.finale_turn = false
    self.turn_log = {}
    if Game.battle.turn_count == 4 and not self.cylinder_unlocked then
        self.pending_cutscene = "discovery"
    end
end

--- After the grand finale the battle doesn't go back to the menu: Pete's last stand plays and
--- the battle ends (part 4, 175-216).
function PeteVB:onTurnEnd()
    if self.finale_done then
        if not self.after_finale_started then
            self.after_finale_started = true
            Game.battle:startCutscene(function(cutscene) self:afterFinale(cutscene) end)
        end
        return true -- no more turns
    end
end

-- The ending plays on the set once the battle is gone. Normally the intro cutscene (which
-- started the battle and is still waiting on it) runs it itself; if the battle was started some
-- other way, start it here as soon as no other cutscene is running.
function PeteVB:onReturnToWorld(events)
    if not self.finale_done and not self.fight_route then return end
    Game:setFlag("petevb_fight_done", true)
    Game:setFlag("petevb_fight_route", self.fight_route or false)
    local function start()
        if Game:getFlag("petevb_ending_started") then return end
        if Game.world:hasCutscene() then
            Game.world.timer:after(1 / 30, start)
            return
        end
        Game:setFlag("petevb_ending_started", true)
        Game.world:startCutscene("pete_ending", self.pacify_route and "pacify" or (self.fight_route and "fight" or "start"))
    end
    Game.world.timer:after(1 / 30, start)
end

---------------------------------------------------------------------------
-- Music, as in the recordings: the battle theme cuts out for the quick draw (showdown stings
-- instead) and on Pete's rage before the finale; the finale has its own song; when the battle
-- theme comes back it picks up at 68.9 s (the same place every time in the recordings).
---------------------------------------------------------------------------
PETE_MUSIC_RESUME = 68.9

function PeteVB:stopMusic()
    local m = Game.battle and Game.battle.music
    if m then m:stop() end
end

function PeteVB:resumeBattleMusic(from)
    local m = Game.battle and Game.battle.music
    if not m then return end
    m:play("pete_battle", 1, 1)
    m:setLooping(true)
    m:seek(from or PETE_MUSIC_RESUME)
end

function PeteVB:playSong(name)
    local m = Game.battle and Game.battle.music
    if not m then return end
    m:play(name, 1, 1)
    m:setLooping(false)
end

function PeteVB:update()
    super.update(self)
    local battle = Game.battle
    if self.held_actions and battle.background and battle.background.t >= 10.13 then
        self.held_actions = nil
        battle:processCharacterActions()
    end
    -- during attacks the HP row sits 19 px lower than Kristal puts it (measured: top line y 344)
    local ui = battle.battle_ui
    if ui then
        local want = (battle.state == "DEFENDINGBEGIN" or battle.state == "DEFENDING") and 19 or 0
        if not ui.animation_done then
            ui.pete_off = 0
        else
            local cur = ui.pete_off or 0
            local nxt = MathUtils.approach(cur, want, 4 * DTMULT)
            ui.y = ui.y + (nxt - cur)
            ui.pete_off = nxt
        end
    end
    -- Coming from the intro, the battle fades in from white (the theme starts with it)
    if Mod.pete_white_in then
        Mod.pete_white_in = false
        local white = Rectangle(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
        white:setColor(1, 1, 1)
        white.alpha = 0.85
        white.layer = BATTLE_LAYERS["top"]
        Game.battle:addChild(white)
        Game.battle.timer:tween(0.35, white, { alpha = 0 }, "linear", function() white:remove() end)
    end
    -- Run a cutscene before the menu opens (Kristal shows the menu first, so start it right after)
    if self.pending_cutscene and Game.battle.state == "ACTIONSELECT" and not Game.battle.cutscene then
        local which = self.pending_cutscene
        self.pending_cutscene = nil
        -- nobody's menu is open while they talk (the HP boxes stay closed, like the recording)
        local selecting = Game.battle.current_selecting
        Game.battle.current_selecting = 0
        local cs = Game.battle:startCutscene(function(cutscene) self[which](self, cutscene) end)
        cs:after(function()
            if not Game.battle then return end
            Game.battle.current_selecting = selecting > 0 and selecting or 1
            Game.battle:setState("ACTIONSELECT", "CUTSCENE")
            Game.battle.battle_ui.current_encounter_text = { text = self:getEncounterText() }
            Game.battle:setEncounterText(Game.battle.battle_ui.current_encounter_text, false)
        end)
    end
end

function PeteVB:getNextWaves()
    local turn = Game.battle.turn_count
    self.wave_round = 0
    if self.practice then
        -- the first go is the recording's pattern, after that it's new every time
        self.wave_round = self.practice_round
        self.practice_round = self.practice_round + 1
        return { self.practice.wave }
    end
    if turn == 1 then return { "pete_lockandloaded" } end
    if turn == 2 then return { "pete_boot" } end
    if turn == 3 then return { "pete_holes" } end
    local d, round = self:getDTurn()
    -- the attacks switch their patterns up each time they come round (see PeteRound)
    self.wave_round = round or 0
    if d and d.wave then return { d.wave } end
    -- Only reachable if the distract turns are skipped somehow: go straight to the finale
    return { "pete_finale" }
end

---------------------------------------------------------------------------
-- Helpers
---------------------------------------------------------------------------

local function party(id) return Game.battle:getPartyBattler(id) end

-- Where the speech bubbles sit in the recordings (the tip of the tail; the box is centred on it
-- vertically): Pete's always open to the left of him at the same spot, the party's to the right
-- of whoever's talking.
local BUBBLE_AT = { pete = { 403, 159 }, kris = { 160, 130 }, susie = { 168, 201 }, ralsei = { 158, 290 } }

--- Party member speech bubble (to the right of them, tail pointing back at them)
--- `auto`: the bubble moves on by itself once it's typed (lines that get cut off)
local function say(cutscene, id, text, auto)
    local b = party(id)
    if not b then return end
    local at = BUBBLE_AT[id]
    if at then
        cutscene:battlerText(b, text, { right = true, x = at[1], y = at[2], auto = auto })
    else
        cutscene:battlerText(b, text, { right = true, auto = auto })
    end
end

local function pete_say(cutscene, text)
    local at = BUBBLE_AT.pete
    cutscene:battlerText(Game.battle.encounter.pete, text, { x = at[1], y = at[2] })
end

--- Splits a line into bubble-sized pieces: the bubbles are a fixed size (like the recordings),
--- so a long line is word-wrapped to 16 letters a row and 4 rows a bubble, and goes on into
--- the next bubble instead of spilling out of the box.
local BUBBLE_COLS, BUBBLE_ROWS = 16, 4
local function bubbleChunks(text)
    text = text:gsub("^%* ", ""):gsub("\n%* ", " "):gsub("\n", " "):gsub("%s+", " ")
    local rows, row = {}, ""
    for word in text:gmatch("%S+") do
        if row == "" then
            row = word
        elseif #row + 1 + #word <= BUBBLE_COLS then
            row = row .. " " .. word
        else
            table.insert(rows, row)
            row = word
        end
    end
    if row ~= "" then table.insert(rows, row) end
    local chunks = {}
    for i = 1, #rows, BUBBLE_ROWS do
        table.insert(chunks, table.concat(rows, "\n", i, math.min(#rows, i + BUBBLE_ROWS - 1)))
    end
    return chunks
end

--- One of Pete's lines that ISN'T from the recordings: in his speech bubble like all his lines in
--- the animation, wrapped to fit (and split over more bubbles if it's long).
local function pete_box(cutscene, text)
    for _, chunk in ipairs(bubbleChunks(text)) do pete_say(cutscene, chunk) end
end

--- A party member's new line (the INTERVENTION): in their speech bubble like the animation's
--- battle lines (the portrait text box is only for the scene where they learn the new acts).
local function say_new(cutscene, id, text)
    for _, chunk in ipairs(bubbleChunks(text)) do say(cutscene, id, chunk) end
end

--- Textbox line with a portrait. The video uses a smaller, proportional font for these, with
--- wider spaces and the lines 28 px apart (main_talk; see the BattleUI hook in mod.lua for
--- where they go).
local function talk(cutscene, text, face, who, auto)
    cutscene:text(text, face, who, { font = "main_talk", auto = auto })
end

local function goDark(pete)
    Game.battle.encounter.dark_line = true
    Game.battle:darken()
    pete:setAnimation("dark")
end

---------------------------------------------------------------------------
-- Enemy-turn dialogue
---------------------------------------------------------------------------

-- Attack practice: just the line Pete says right before each attack
local PRACTICE_LINES = {
    pete_lockandloaded = "Lock and loaded.",
    pete_boot = "There's something\non your face...\nIT'S MY BOOT!",
    pete_holes = "Let's put some\nholes into ya!",
}

function PeteVB:getDialogueCutscene()
    local turn = Game.battle.turn_count
    local pete = self.pete
    if self.pacify_route then
        return function(cutscene) self:pacifyRouteEnd(cutscene) end
    end
    if self.fight_route then
        return function(cutscene) self:fightRouteEnd(cutscene) end
    end
    if self.practice then
        local wave = self.practice.wave
        return function(cutscene)
            if wave == "pete_finale" then
                -- he winds up the lasso; the throw starts the finale
                pete:setAnimation("windup")
                cutscene:wait(10 / 15)
                return
            end
            local line = PRACTICE_LINES[wave] or self:darkLineFor(wave)
            goDark(pete)
            if line then pete_say(cutscene, line) end
        end
    end
    -- the Grand Finale starts once his MERCY is about to reach 100
    self.finale_turn = self.cylinder_unlocked and not self.finale_done and pete.mercy >= PETE_FINALE_MERCY
    if turn == 1 then
        return function(cutscene)
            say(cutscene, "ralsei", "But why us\nspecifically\nMr. Pete?")
            say(cutscene, "ralsei", "Why do you\nneed to get\nrid of us?")
            pete:setAnimation("talk")
            pete_say(cutscene, "That's\nPete n VB\nto you, boy.")
            pete:setAnimation("idle")
            pete_say(cutscene, "Secondly.")
            pete_say(cutscene, "Lightners\nlike you\nwould foil\nmy plans.")
            goDark(pete)
            pete_say(cutscene, "Lock and loaded.")
        end
    elseif turn == 2 then
        return function(cutscene)
            say(cutscene, "susie", "Okay so,\nyou need to\nlike, relax\nokay.")
            say(cutscene, "susie", "You're going\nto pop a\nvein if you\ndo...")
            -- (full video 227) the SHUT UP makes Susie jump (shocked); (229) she yells back,
            -- exasperated; (231) back to normal
            local susie_b = party("susie")
            local function pose(tex, ox, oy)
                if susie_b and susie_b.sprite then susie_b.sprite:setCustomSprite(tex, ox, oy) end
            end
            pete:setAnimation("aim")
            cutscene:shakeCamera(4)
            pose("party/susie/dark/shock_right", -11, -1)
            pete_say(cutscene, "[font:main_mono,32]SHUT UP")
            pete_say(cutscene, "I don't\nwant to\nhear it.")
            pose("party/susie/dark/exasperated_right", 0, 1)
            say(cutscene, "susie", "YOU DON'T\nHAVE TO\nSCREAM IT\nINTO MY EAR!")
            if susie_b then susie_b:resetSprite() end
            pete:setAnimation("idle")
            say(cutscene, "ralsei", "Can't we\njust talk\nabout it?")
            pete:setAnimation("talk")
            pete_say(cutscene, "You just\ncan't stop\ntalking,\ncan you?")
            goDark(pete)
            -- (235) Ralsei throws his arms up at this one
            local ralsei_b = party("ralsei")
            if ralsei_b and ralsei_b.sprite then ralsei_b.sprite:setCustomSprite("party/ralsei_startled", -13, 12) end
            pete_say(cutscene, "There's something\non your face...\nIT'S MY BOOT!")
            if ralsei_b then ralsei_b:resetSprite() end
        end
    elseif turn == 3 then
        return function(cutscene)
            say(cutscene, "ralsei", "Please, Pete!")
            say(cutscene, "ralsei", "Things don't\nhave to end\nlike this!")
            pete:setAnimation("reload")
            Game.battle:addChild(PopText("CLICK!", pete.x - 110, pete.y - 90, { 0.6, 0.6, 0.6 }, 14, 1.2, -0.2))
            Assets.playSound("locker")
            -- (259.5) he trails off as Pete ignores him and carries straight on (0.3 s later)
            say(cutscene, "ralsei", "I just know\ndeep in your\nheart that\nyou still-[wait:9]", true)
            pete:setAnimation("idle")
            -- (260.5-263.0) Ralsei, hands together, pleading at him (sprite from the video)
            local ralsei_b = party("ralsei")
            if ralsei_b and ralsei_b.sprite then ralsei_b.sprite:setCustomSprite("party/ralsei_plead", RALSEI_PLEAD[1], RALSEI_PLEAD[2]) end
            say(cutscene, "ralsei", "Aaaaaaaand\nthat's you\nignoring\nme...")
            if ralsei_b then ralsei_b:resetSprite() end
            goDark(pete)
            pete_say(cutscene, "Let's put some\nholes into ya!")
        end
    end
    local d = self:getDTurn()
    if d then
        return function(cutscene)
            if d.standup then
                -- (103.4) he stands up and stomps around in a rage: the music cuts out on the first
                -- stomp (103.65) and stays off until the finale's song; he turns his back and fumes,
                -- steam blowing out of his head (105.0), then crouches back down (106.2)
                -- (the sounds run on the battle timer so they stay on the animation's beat)
                pete:setAnimation("rage")
                local timer = Game.battle.timer
                local done = false
                timer:after(0.28, function()
                    self:stopMusic()
                    Assets.playSound("impact")
                end)
                timer:after(0.78, function() Assets.playSound("impact") end)
                timer:after(1.3, function() Assets.playSound("petevb_steam") end)
                timer:after(2.8, function() done = true end)
                -- (full video 663.0-665.5) Susie jumps and Ralsei nearly falls over backwards
                -- (Ralsei's sprite is cut from the video)
                local susie_b, ralsei_b = party("susie"), party("ralsei")
                timer:after(0.4, function()
                    if susie_b and susie_b.sprite then
                        susie_b.sprite:setCustomSprite("party/susie/dark/shock_right", -11, -1)
                    end
                    if ralsei_b and ralsei_b.sprite then
                        ralsei_b.sprite:setCustomSprite("party/ralsei_startled", -13, 12)
                    end
                end)
                timer:after(2.9, function()
                    if susie_b then susie_b:resetSprite() end
                    if ralsei_b then ralsei_b:resetSprite() end
                end)
                cutscene:wait(function() return done end)
                pete:setAnimation("rage_hold")
                cutscene:wait(0.1)
                -- (106.3) his line, then dead silence while he glares
                pete_say(cutscene, d.comeback)
                -- (108.67) a moment of silence, then he winds up the lasso; the throw starts the finale
                cutscene:wait(1.0)
                pete:setAnimation("windup")
                cutscene:wait(10 / 15)
                return
            end
            local _, round = self:getDTurn()
            if self.empty_this_turn then
                -- they emptied his cylinder: his line from the video (the first time round; after
                -- that it's a new line, so it goes in the text box)
                self:peteLine(cutscene, self:dLine(d, "comeback"), (round or 0) > 0)
            else
                -- nobody touched his cylinder this turn (not in the recordings: text box)
                self:peteLine(cutscene, self:quietLine(d), true)
            end
            pete:setAnimation("idle")
            -- anything new (not from the recordings) only comes once the recording's lines for
            -- this turn are used up: never in front of them, and in the text box
            self:extraLines(cutscene, (round or 0) > 0)
            if d.dark then
                goDark(pete)
                pete_say(cutscene, d.dark)
            end
        end
    end
end

---------------------------------------------------------------------------
-- Distract turns (fight video ~5:45 onward). Lines are exactly as in the recordings.
---------------------------------------------------------------------------

-- MERCY needed for the Grand Finale (the video reaches the finale at 90%: 15 emptied cylinders x 6%)
PETE_FINALE_MERCY = 90

-- Encounter text the first turn his MERCY passes each mark (new)
PETE_MERCY_TEXT = {
    { 20, "* Pete's trigger finger is getting\ntired." },
    { 40, "* Pete's hat is starting to droop." },
    { 55, "* Pete keeps reloading an empty gun\nout of habit." },
    { 70, "* VB whispers something to Pete.\n* He doesn't want to hear it." },
}

-- Pete when nobody touched his cylinder this turn (new lines)
PETE_QUIET = {
    "Y'all done\nfoolin'\naround?",
    "Heh. Thought\nso.",
    "That all\nya got,\npartners?",
    "Yer wastin'\nmy daylight.",
    "Y'all just\ngonna stand\nthere?",
    "VB, they're\nstarin' at\nus again.",
    "Quiet as a\ngraveyard.\nFittin'.",
}
PETE_QUIET_DISTRACTED = {
    "Real cute,\nkid. Now\nwhere was I?",
    "Stop wigglin'\nat me like\nthat!",
    "...I wasn't\nwatchin'.\nHonest.",
    "Them's some\nfancy feet.\nDon't care.",
    "Was that\nthe two-step?\nNo. Focus.",
}
-- Pete's reactions to things the recordings never show (new lines)
PETE_REACT = {
    buster = { "Yeehaw! Now\nTHAT'S a\nbuster!", "Purple\nfireworks?\nCute.", "Watch the\nhat! WATCH\nTHE HAT!" },
    heal = { "Patchin'\nyerselves\nup, huh?", "Heal all\nya want.\nI got\nbullets." },
    pacify = { "Sleepy?\nMe? I ain't\nsleepy!", "Nice lullaby,\nfluff ball.\nDidn't\nwork." },
    spell = { "Magic\ntricks don't\nscare me!", "Sparkles\nain't gonna\nsave ya." },
    fight = { "Ow! Watch\nit, kid!", "That all\nya got in\nthat arm?", "Hit me again\nan' see what\nhappens." },
    item = { "Snack time,\nhuh? Don't\nchoke.", "Eat up.\nYou'll need\nit." },
    spare = { "Spare ME?\nAin't you\ngenerous.", "I ain't\nyellow,\nkid!" },
    intervention = { "Y'all done\nwith yer\nlittle\nmeetin'?", "Circle time\nis OVER!" },
    check = { "Quit\nlookin' me\nup and\ndown!", "Take a\npicture, it'll\nlast longer." },
    defend = { "Hidin'\nbehind yer\nhands?", "Duckin' and\ncoverin'?\nSmart." },
    reason = { "Talk, talk,\ntalk.", "I ain't\nlistenin'!\nLA LA LA!", "Words don't\nstop\nbullets, kid." },
}

local DTURNS = {
    {   -- turn 4
        flavor = "* The cactus suplexes him back.",
        susie = "What the\nhell are\nyou doing.\nStop that.",
        ralsei = "Quit it.",
        comeback = "Ooooh why\nI oughta.",
        dark = "A friend for a\nfriend, let them\nhave some fun!",
        flavor2 = { "* VB is humming a cowboy tune.\n* It's mostly the letter E.", "* Pete checks his cylinder. Still there.", "* Pete spins his revolver.\n* It flies off. He pretends it didn't." },
        again = {
            { susie = "Hands off\nthe iron,\nmissy!", ralsei = "Not you\ntoo, fluff\nball!", comeback = "Y'all are\nworse than\ntumbleweeds." },
            { susie = "I'm countin'\nmy bullets\nevery night\nnow!", ralsei = "Does yer\nmama know\nyou steal?", comeback = "Fine! I got\nmore where\nthat came\nfrom!" },
        },
        wave = "pete_yeehaw",
    },
    {   -- turn 5
        flavor = "* Pete tries to stomp his feet, but ends\nup tap dancing instead.",
        susie = "Again with\nthis??",
        ralsei = "Hands off!",
        comeback = "Of course\nyou know\nthis means\nwar!",
        dark = "Onwards my steed!\nLet's reach new\nhorizons!",
        flavor2 = { "* A puppet horse whinnies somewhere\noff-screen.", "* Pete is practicing his yodel.", "* Pete's spurs jingle menacingly.\n* Then they jingle less menacingly." },
        again = {
            { susie = "My bullets\nain't yer\nchew toys!", ralsei = "Quit\ntiptoein'\nround my\nholster!", comeback = "Giddy up,\nyou\nvarmints!" },
            { susie = "You again?!", ralsei = "Polite AND\nsneaky. I\nhate it.", comeback = "This town\nain't big\nenough!" },
        },
        wave = "pete_horse",
    },
    {   -- turn 6
        flavor = "* Pete's bullets grew legs and ran away.",
        susie = "Are you\ntrying to\ntell me\nsomething?",
        ralsei = "What a\nwaste of\nenergy.",
        comeback = "And a waste\nof time!",
        dark = "Let's make some\nnoise!",
        flavor2 = { "* Smells like gunpowder and cactus.", "* The bullets are counting themselves.", "* Pete counts his bullets on his\nfingers. He runs out of fingers." },
        again = {
            { susie = "Hey! Them's\nnew\nbullets!", ralsei = "You owe me\nsix bullets,\nboy.", comeback = "Loud and\nproud, that's\nme!" },
            { susie = "Put 'em\nBACK!", ralsei = "Gentle\nhands...\nstill\nstealin'!", comeback = "I'll just\nreload.\nAgain." },
        },
        wave = "pete_noise",
    },
    {   -- turn 7
        flavor = "* The bullets are having a good game of\nblack jack. The green one is losing.",
        susie = "This is\ngetting old\nreal fast.",
        ralsei = "What in\ntarnation.",
        comeback = "That's\nenough out\nof you.",
        dark = "I'm a-givin' ya\none second to\ndraw a gun!",
        flavor2 = { "* Somewhere, a tumbleweed rolls by.", "* Pete polishes his badge with his\nsleeve.", "* The cardboard cowboys are waiting\nfor their cue." },
        again = {
            { susie = "Keep yer\npaws off\nmy six-\nshooter!", ralsei = "Real\nquick fingers\nfer a\nfluff ball.", comeback = "Draw, or\ndon't. Yer\nchoice." },
            { susie = "That's\nTHEFT,\npurple!", ralsei = "Bless yer\nheart.\nNow git!", comeback = "Ya can't\nempty my\nspirit!" },
        },
        wave = "pete_draw",
    },
    {   -- turn 8
        flavor = "* The air crackles with freedom.",
        susie = "Are y'all\nseeing\nwhat I'm\nseeing?",
        ralsei = "*Unintelli-\ngible\ngrumbling*",
        comeback = "*GRUMBLE\nGRUMBLE*",
        dark = "Tighten your\nboots, things'll\nget ugly.",
        flavor2 = { "* Pete's boots squeak.", "* VB is taking a nap in his chest.", "* Pete is tapping his foot.\n* It's either rhythm or rage." },
        again = {
            { susie = "I can hear\nyou chewin'\non 'em!", ralsei = "*Even more\ngrumbling*", comeback = "*GRUMBLE\nGRUMBLE\nGRUMBLE*" },
            { susie = "Stop.\nTakin'. My.\nBullets.", ralsei = "...Why are\nyou like\nthis.", comeback = "Boots on.\nTight." },
        },
        wave = "pete_bootstomp",
    },
    {   -- turn 9 (part 4, 34-76): he just stares and says nothing
        flavor = "* Pete wasn't actually grumbling, he\njust said \"GRUMBLE\" out loud.",
        susie = "...",
        ralsei = "...",
        comeback = "...",
        dark = "Ready. Aim. FIRE!",
        flavor2 = { "* Pete is running out of patience.", "* The black and white hurts your eyes.", "* Pete's knuckles are white.\n* Well, everything is white." },
        again = {
            { susie = "...", ralsei = "...", comeback = "...Keep\ngoin'. See\nwhat\nhappens." },
            { susie = "...", ralsei = "...", comeback = "..." },
        },
        wave = "pete_fire",
    },
    {   -- turn 10 (part 4, 77-110): he stands up tall and goes for the grand finale
        flavor = "* Destiny awaits.",
        susie = "...",
        ralsei = "...",
        comeback = "I can go on\nfor so long\nbut this\nends NOW!",
        standup = true,
        dark = nil,
        wave = "pete_finale",
    },
}

--- The line Pete says right before one of the distract-turn attacks (attack practice).
function PeteVB:darkLineFor(wave)
    for _, d in ipairs(DTURNS) do
        if d.wave == wave then return d.dark end
    end
end

--- The distract-turn data for this turn, or nil before the cylinder plan. The six attack turns
--- (YEE-HAW ... FIRE) come round in order; the last entry, the Grand Finale, is used once MERCY is
--- about to reach 100. Also returns how many times the six have already come round.
-- The order the six attack turns come round in: the recording's order the first time, then
-- shuffled differently every time round so the fight doesn't just repeat itself.
local DTURN_ORDERS = {
    { 1, 2, 3, 4, 5, 6 },
    { 3, 6, 1, 5, 2, 4 },
    { 5, 1, 4, 2, 6, 3 },
    { 2, 4, 6, 1, 3, 5 },
}

function PeteVB:getDTurn()
    if not self.cylinder_unlocked and Game.battle.turn_count < 4 then return nil end
    if self.finale_turn then return DTURNS[#DTURNS], 0 end
    local n = math.max(0, Game.battle.turn_count - 4)
    local cycle = #DTURNS - 1
    local round = math.floor(n / cycle)
    local order = DTURN_ORDERS[(round % #DTURN_ORDERS) + 1]
    return DTURNS[order[(n % cycle) + 1]], round
end

--- Pete's line when nobody emptied his cylinder this turn.
--- Pete's line `key` for distract turn `d`, varied the second and later times round.
function PeteVB:dLine(d, key)
    local _, round = self:getDTurn()
    if d.again and round and round > 0 then
        local set = d.again[((round - 1) % #d.again) + 1]
        if set and set[key] then return set[key] end
    end
    return d[key]
end

function PeteVB:quietLine(d)
    local lines = PETE_QUIET
    if self:did("ACT", "Distract") then lines = PETE_QUIET_DISTRACTED end
    self.quiet_i = (self.quiet_i or 0) + 1
    return lines[((self.quiet_i - 1) % #lines) + 1]
end

--- Pete reacts to a spell, an item, a FIGHT, SPARE or DEFEND this turn (none of these are in the
--- recordings, so these lines are new). At most one reaction a turn.
function PeteVB:reactLine(cutscene)
    local pete = self.pete
    local function pick(key)
        local lines = PETE_REACT[key]
        self.react_i = self.react_i or {}
        self.react_i[key] = (self.react_i[key] or 0) + 1
        return lines[((self.react_i[key] - 1) % #lines) + 1]
    end
    local key
    if self:did("SPELL", "buster") then key = "buster"
    elseif self:did("SPELL", "pacify") then key = "pacify"
    elseif self:did("SPELL", "heal") then key = "heal"
    elseif self:did("SPELL") then key = "spell"
    elseif self:did("ATTACK") or self:did("AUTOATTACK") then key = "fight"
    elseif self:did("ITEM") then key = "item"
    elseif self:did("SPARE") then key = "spare"
    elseif self:did("ACT", "Intervention") then key = "intervention"
    elseif self:did("ACT", "Check") then key = "check"
    elseif Game.battle.turn_count > 3 and (self:did("ACT", "Reason") or self:did("XACT", "Reason")) then key = "reason"
    elseif self:did("DEFEND") and #self.turn_log > 0 and not self:did("ACT") then key = "defend"
    end
    if not key then return end
    pete:setAnimation("talk")
    pete_box(cutscene, pick(key))
    pete:setAnimation("idle")
end

--- New lines after the recording's for this turn: a reaction to what the party did (the second
--- time round and later) and the INTERVENTION talk if they called one.
function PeteVB:extraLines(cutscene, reactions)
    if reactions then self:reactLine(cutscene) end
    local scene = self.pending_intervention
    self.pending_intervention = nil
    if scene then
        for _, line in ipairs(scene) do
            if line[2] then
                say_new(cutscene, line[3], line[1])
            elseif line.pete then
                pete_box(cutscene, line[1])
            else
                cutscene:text(line[1])
            end
        end
    end
end

--- A Pete line; right after a cylinder was emptied he reloads ("6/6" + CLICK!) while saying it.
--- `boxed`: it's not one of the recording's lines, so it's wrapped to fit his bubble.
function PeteVB:peteLine(cutscene, text, boxed)
    local pete = self.pete
    if self.reload_next then
        self.reload_next = false
        pete:setAnimation("unstare")
        Assets.playSound("locker")
        Game.battle:addChild(PopText("6/6", pete.x - 64, pete.y - 96, { 0.75, 0.75, 0.75 }, 28, 1.6))
        Game.battle:addChild(PopText("CLICK!", pete.x - 70, pete.y - 54, { 0.7, 0.7, 0.7 }, 14, 1.2, -0.15))
    end
    if boxed then pete_box(cutscene, text) else pete_say(cutscene, text) end
end

---------------------------------------------------------------------------
-- Turn 4 opener: Susie's idea (fight video ~1:48-2:50). The portraits ("pv_...") are the
-- animation's own, cut from the full video (4:36-5:36) at native size and lined up with it.
---------------------------------------------------------------------------

function PeteVB:discovery(cutscene)
    local pete = self.pete
    talk(cutscene, "* I don't know about you guys, but\nI'm starting to think our words\nwon't reach jack here.", "pv_lookaway", "susie")
    talk(cutscene, "* There have to be some way to\nreach him before his bullets\nreach us!", "pv_worried", "ralsei")
    -- (her face changes as she gets it: eyes shut, "WAIT!", then the grin)
    talk(cutscene, "* Wait,[wait:3][face:pv_wait] WAIT![wait:5][face:pv_grin]\n  THAT'S IT!", "pv_think", "susie")
    -- (full video 286.8-293.0) she starts working the cylinder as the line comes up: the whole
    -- grab, reach and pull, over and over until the QTE starts
    local loop = self:grabLoop("susie")
    cutscene:text("* Susie's [color:#ff80ff]S-Action[color:reset] changed into\n\"Empty Cylinder\".")
    self:setXAction("susie", "Empty Cylinder", "Wonder if\nI can eat\nthese?")

    -- Susie goes for it right away
    pete_say(cutscene, "Wait, what\nthe hell\nare you\ndoing?!")
    Game.battle.timer:cancel(loop)
    self:grabQTE(cutscene, "susie")
    pete:setAnimation("talk")
    pete_say(cutscene, "...")
    pete:setAnimation("reload")
    Assets.playSound("locker")
    Game.battle:addChild(PopText("CLICK!", pete.x - 70, pete.y - 54, { 0.7, 0.7, 0.7 }, 14, 1.2, -0.15))
    pete_say(cutscene, "You got\nalot of\nnerve to do\nthat.")
    pete:setAnimation("talk")
    pete_say(cutscene, "So stop it.")
    pete:setAnimation("idle")

    talk(cutscene, "* Ohhh I see!", "pv_happy", "ralsei")
    talk(cutscene, "* By emptying his cylinder\nthen he'll eventually be out of\nammunition!", "pv_explain", "ralsei")
    talk(cutscene, "* There's just one little issue.", "pv_issue", "susie")
    talk(cutscene, "* Huh?", "pv_huh", "ralsei")
    talk(cutscene, "* I only managed to do it when he\nhad his guard down.", "pv_guard", "susie")
    talk(cutscene, "* So I need Kris to distract him,\njust so me and Ralsei can empty\nhis cylinder without problem.", "pv_plan", "susie")
    cutscene:text("* Susie forced Ralsei to learn\n\"empty cylinder\".")
    talk(cutscene, "* Wait huh, me??", "pv_me", "ralsei")
    -- (cut off: Pete's SHUT UP comes in the moment the line is out, no button press)
    talk(cutscene, "* I'm pretty good at di-", "pv_good", "ralsei", true)
    -- (full video 322.0) Pete's had enough: he goes dark, draws on them and yells; Susie and
    -- Ralsei jump (Susie's "shock_right", Ralsei's hands-on-head shock cut from the video).
    -- (325.75) Susie yells back (exasperated); (327.75) everyone back to normal
    local susie_b, ralsei_b = party("susie"), party("ralsei")
    local function pose(b, tex, ox, oy)
        if b and b.sprite then b.sprite:setCustomSprite(tex, ox, oy) end
    end
    pete:setAnimation("dark_aim")
    pose(susie_b, "party/susie/dark/shock_right", -11, -1)
    pose(ralsei_b, "party/ralsei_shock", -4, 10)
    cutscene:shakeCamera(4)
    pete_say(cutscene, "[font:main_mono,32]SHUT UP")
    pete_say(cutscene, "I'm getting\nreal tired\nof you two\ntalking!")
    pose(susie_b, "party/susie/dark/exasperated_right", 0, 1)
    say(cutscene, "susie", "DAMN!!\nGIVE US A\nMINUTE!")
    if susie_b then susie_b:resetSprite() end
    if ralsei_b then ralsei_b:resetSprite() end
    pete:setAnimation("idle")
    talk(cutscene, "* Listen Ralsei, trust me and\nfollow my lead!", "pv_listen", "susie")
    talk(cutscene, "* You and I can do this dude!", "pv_dude", "susie")
    talk(cutscene, "* ...", "pv_dots", "ralsei")
    talk(cutscene, "* Alright Susie,[face:pv_alright_b] let's empty\nthat cylinder!", "pv_alright", "ralsei")
    cutscene:text("* Ralsei's [color:#80ff80]R-Action[color:reset] changed into\n\"empty cylinder\".")
    self:setXAction("ralsei", "Empty Cylinder", "How does\nthe green\none fit?")

    self.pete:unlockDistract()
    self.cylinder_unlocked = true
    self.reload_next = false
end

--- Replace a party member's X-Action
function PeteVB:setXAction(id, name, desc)
    for _, x in ipairs(Game.battle.xactions) do
        if x.party == id then
            x.name = name
            x.description = desc
            return
        end
    end
    Game.battle:registerXAction(id, name, desc)
end

local GRAB_OFS = { susie = { { 3, 2 }, { 5, 2 } }, ralsei = { { -3, 6 }, { -2, 6 } } }
-- Two animations that take turns, one per bullet popped (recording at 60 fps, both QTEs):
-- 1st, 3rd, 5th pop: pull (front, frames 4-5-6); 2nd, 4th, 6th pop: reach (back, frames 1-2-3).
-- Each frame lasts 5/60 s and the last one holds until the next pop.
local GRAB_PULL = { { 4, 5 / 60 }, { 5, 5 / 60 }, { 6, 0 } }
local GRAB_REACH = { { 1, 5 / 60 }, { 2, 5 / 60 }, { 3, 0 } }

--- The grab animation on a loop (1, 2, 3 held, 4, 5, 6 held: 2/2/4 frames at 24 fps each half).
function PeteVB:grabLoop(who)
    local b = party(who)
    local seq = { { 1, 2 }, { 2, 2 }, { 3, 4 }, { 4, 2 }, { 5, 2 }, { 6, 4 } }
    return Game.battle.timer:script(function(wait)
        while true do
            for _, st in ipairs(seq) do
                if b and b.sprite then
                    local o = GRAB_OFS[who][st[1] <= 3 and 1 or 2]
                    b.sprite:setCustomSprite("party/" .. who .. "_grab_" .. st[1], o[1], o[2])
                end
                wait(st[2] / 24)
            end
        end
    end)
end

--- Plays the cylinder QTE inside a cutscene and waits for it.
function PeteVB:runCylinder(cutscene, on_pop)
    local qte = CylinderQTE(self.pete)
    qte.on_pop = on_pop
    Game.battle:addChild(qte)
    cutscene:text("* Press (Z) at the correct timing.", nil, nil, { wait = false, advance = false })
    cutscene:wait(function() return qte.done end)
    cutscene:closeText()
    if qte.popped > 0 then
        self.empty_this_turn = true
        -- he only reloads ("6/6" + CLICK!) if something was actually taken out of the cylinder
        self.reload_next = true
    end
    return qte.popped
end

--- Susie's / Ralsei's "Empty Cylinder" action (from the enemy's onAct)
function PeteVB:emptyCylinder(cutscene, who, enemy)
    local pete = self.pete
    if not enemy.distracted then
        pete:setAnimation("aim")
        pete_say(cutscene, "Not while\nI'm lookin'.")
        pete:setAnimation("idle")
        cutscene:text("* Pete had his guard up...\n* Maybe someone should distract\nhim first.")
        return
    end
    -- the turn before the finale (MERCY 78+) he only says "..." like the video
    local d = (self.pete.mercy >= 78 and DTURNS[#DTURNS]) or self:getDTurn() or DTURNS[1]
    local reloading = self.reload_next
    local line = self:dLine(d, who) or "Quit it."
    if line:find("seeing\nwhat I'm", 1, true) then
        -- he turns round and looks straight out at us while he says it (r4 0-1.5)
        self.reload_next = false
        pete:setAnimation("look_out")
        pete_say(cutscene, line)
        self.reload_next = reloading
    else
        local _, round = self:getDTurn()
        self:peteLine(cutscene, line, (round or 0) > 0 or line == "Quit it.")
    end
    if reloading then
        -- back to staring at Kris for the next try
        pete:setAnimation("stare")
    end
    self:grabQTE(cutscene, who)
end

--- The cylinder QTE with Susie's or Ralsei's grab animation.
function PeteVB:grabQTE(cutscene, who)
    -- Susie / Ralsei hold the cylinder (frame 3) as soon as the QTE starts; then every bullet they
    -- pop plays the next of their two animations: pull, reach, pull, reach, pull, reach.
    -- Timing and placement from the recording at 60 fps (Susie 186.2-191, Ralsei 193.8-198.5).
    local b = party(who)
    local handle
    local function pose(f)
        if not (b and b.sprite) then return end
        local o = GRAB_OFS[who][f <= 3 and 1 or 2]
        b.sprite:setCustomSprite("party/" .. who .. "_grab_" .. f, o[1], o[2])
    end
    -- (two bullets out at once, off the small ring, play both moves one after the other instead
    -- of the second one cutting the first short)
    local queue, busy = {}, false
    local function run()
        busy = true
        handle = Game.battle.timer:script(function(wait)
            while #queue > 0 do
                local seq = table.remove(queue, 1)
                for _, st in ipairs(seq) do
                    pose(st[1])
                    if st[2] > 0 then wait(st[2]) end
                end
                -- (hold the last pose a moment if another move is waiting)
                if #queue > 0 then wait(4 / 60) end
            end
            busy = false
        end)
    end
    local function play(seq)
        table.insert(queue, seq)
        if not busy then run() end
    end
    play({ { 3, 0 } })
    local pops = 0
    self:runCylinder(cutscene, function()
        pops = pops + 1
        play(pops % 2 == 1 and GRAB_PULL or GRAB_REACH)
    end)
    if handle then Game.battle.timer:cancel(handle) end
    if b then b:resetSprite() end
end

---------------------------------------------------------------------------
-- After the finale (part 4, 175-216)
---------------------------------------------------------------------------

function PeteVB:afterFinale(cutscene)
    local pete = self.pete
    local battle = Game.battle
    pete:setAnimation("idle")
    -- the sky stops drifting for the rest of the fight (r4 175-188)
    if battle.background and battle.background.sky_stopped ~= nil then battle.background.sky_stopped = true end
    -- (175.0-176.4) back from the white; the music stops as he shouts
    cutscene:wait(1.4)
    self:stopMusic()
    pete_say(cutscene, "ENOUGH!!")
    -- (177.7) he throws his lasso: the coil drops down over the three of them (178.5-179.0)...
    pete:setAnimation("lasso")
    cutscene:wait(0.15)
    -- (crack, the coil falling and the rope pulling tight: cut from the recording)
    Assets.playSound("petevb_lassobind")
    cutscene:wait(0.65)
    local coil = Sprite("party/coil", 110, -10)
    coil:setOrigin(0.5, 1)
    coil:setScale(2)
    coil.layer = BATTLE_LAYERS["battlers"] + 1
    battle:addChild(coil)
    coil:slideTo(126, 258, 0.45, "in-quad")
    cutscene:wait(0.5)
    coil:remove()
    for _, b in ipairs(battle.party) do b.visible = false end
    local bundle = Sprite("party/bundle", 128, 260)
    bundle:setOrigin(0.5, 1)
    bundle:setScale(2)
    bundle.layer = BATTLE_LAYERS["battlers"] + 1
    battle:addChild(bundle)
    self.bundle = bundle
    -- (full video 739.5-746: the bundle doesn't wiggle the whole time. It sits still and the
    -- three of them squirm for a moment, about a third of a second, as each of his lines starts)
    local function struggle()
        if bundle.parent then
            bundle:play(1 / 12, false, function() bundle:setFrame(1) end)
        end
    end
    bundle:play(1 / 6, false, function() bundle:setFrame(1) end)
    -- ...and he yanks the bundle over to him (179.1-179.8, traced from the recording)
    local path = { { 0, 128, 260 }, { 0.2, 138, 184 }, { 0.3, 150, 164 }, { 0.4, 170, 136 },
        { 0.5, 188, 156 }, { 0.6, 204, 216 }, { 0.7, 214, 246 }, { 0.8, 222, 276 }, { 1.0, 233, 278 } }
    local t = 0
    battle.timer:during(1.0, function()
        t = t + DT
        for i = 1, #path - 1 do
            local p0, p1 = path[i], path[i + 1]
            if t <= p1[1] then
                local k = (t - p0[1]) / (p1[1] - p0[1])
                bundle:setPosition(p0[2] + (p1[2] - p0[2]) * k, p0[3] + (p1[3] - p0[3]) * k)
                return
            end
        end
        bundle:setPosition(233, 278)
    end, function() bundle:setPosition(233, 278) end)
    cutscene:wait(1.1)
    -- (180.2) gun on them
    pete:setAnimation("aim")
    struggle()
    battle.timer:after(0.85, struggle)
    pete_say(cutscene, "That attack\nwas nothing!\nI have one\nmore in me!")
    struggle()
    pete_say(cutscene, "Say your\nprayers,\nLightners!")
    struggle()
    pete_say(cutscene, "FOR DESTINY\nAWAITS!!!")
    -- (188.5) the screen goes dark and he takes aim...
    self.dark_line = true
    battle:darken()
    pete:setAnimation("dark_end_aim")
    -- (the drum roll that ends in the shot is cut from the recording)
    Assets.playSound("petevb_aimroll")
    -- (the bang in the drum roll is 3.55 s in)
    cutscene:wait(3.55)
    -- (191.9) BANG! - and the kick throws his gun hand up in the air (they flinch in the bundle)
    pete:setAnimation("dark_end_shoot")
    battle:shakeCamera(2)
    struggle()
    cutscene:wait(3.1)
    -- (195.0) from inside the bundle
    local function bundleSay(text)
        cutscene:battlerText(party("susie") or battle.party[1], text, { x = 164, y = 201 })
    end
    bundleSay("Are we...\nDead yet?")
    cutscene:wait(0.4)
    -- (199.0) ...a little BANG! flag pops out of the barrel. It's a toy gun.
    pete:setAnimation("dark_end_flag")
    Assets.playSound("petevb_flag")
    struggle()
    cutscene:wait(2.2)
    -- (201.2) he lowers it, shaken... and a little moth flutters out of his pocket, up past his
    -- face (he flinches, 202.8) and away off the top of his hat
    pete:setAnimation("dark_end_lower")
    self:pocketMoth(0.75)
    cutscene:wait(2.8)
    bundleSay("Got anything\nelse up your\nsleeve?")
    cutscene:wait(0.3)
    pete:setAnimation("dark_end_sigh")
    cutscene:wait(0.8)
    pete_say(cutscene, "...")
    pete_say(cutscene, "I don't.\nI'm fresh\nout of\nideas...")
    -- (213.7) he lets the flag drop and stands there... (full video 774.875) then starts to tip
    -- over: two frames of it in the battle, and mid-fall the picture cuts straight to the set,
    -- where the rest of the fall plays out (774.96 still dropping, 775.0 lands with the thud,
    -- 775.13 flat). No pause, no fade.
    self:fallToSet(cutscene)
end

--- He drops his arms, stands there, starts to tip over, and mid-fall the picture cuts to the set
--- where he finishes falling (used by both endings).
function PeteVB:fallToSet(cutscene)
    local battle = Game.battle
    local pete = self.pete
    pete:setAnimation("dark_end_drop")
    cutscene:wait(1.93)
    pete:setAnimation("dark_end_tip")
    cutscene:wait(1 / 12)
    -- (no battle transition, so Kristal won't call onReturnToWorld itself; the ending cutscene
    -- starts once the intro cutscene that started the battle resumes, but the set is already
    -- arranged for it on this very frame)
    self:onReturnToWorld({})
    battle:returnToWorld()
    self:stageEnding(true)
end

-- FIGHT route (not in the animation, which only has the talking-down route): knock his HP down
-- to nothing and the show ends there, no Grand Finale. He's beaten, not hurt for good: he stays
-- down on the set, and the party take the ShadowCrystal and go.
function PeteVB:fightRouteEnd(cutscene)
    local pete = self.pete
    self:stopMusic()
    goDark(pete)
    pete:setAnimation("hurt")
    cutscene:wait(1.0)
    pete:setAnimation("dark")
    pete_say(cutscene, "Heh...\nheh...")
    pete_say(cutscene, "Y'all went\nand actually\ndid it.")
    say(cutscene, "susie", "We kinda\nhad to,\ndude.")
    say(cutscene, "ralsei", "Mr. Pete!\nAre you\nalright?!")
    pete_say(cutscene, "Never better,\nlil' fluff\nball...")
    -- he drops the gun and folds up; partway down, the picture cuts to the set, like the
    -- other ending
    pete:setAnimation("dark_fall")
    cutscene:wait(0.55)
    self:onReturnToWorld({})
    Game.battle:returnToWorld()
    self:stageEnding(true)
end

-- PACIFY route (new too): worn down to TIRED, Ralsei sings him to sleep. He nods off standing,
-- folds up, and the party take the ShadowCrystal while he snores.
function PeteVB:pacifyRouteEnd(cutscene)
    local pete = self.pete
    self.fight_route = true   -- (the set is arranged the same way: nobody's lassoed)
    self:stopMusic()
    goDark(pete)
    pete:setAnimation("dark")
    pete_say(cutscene, "Sleepy...?\nMe...?")
    pete_say(cutscene, "I ain't...\nsleepy...")
    pete_say(cutscene, "Just gonna...\nrest my eyes\nfer a sec...")
    say(cutscene, "ralsei", "It...\nit worked!")
    say(cutscene, "susie", "He fell\nasleep MID-\nFIGHT?!")
    pete:setAnimation("dark_fall")
    cutscene:wait(0.55)
    self:onReturnToWorld({})
    Game.battle:returnToWorld()
    self:stageEnding(true)
end

-- The moth out of Pete's empty pocket (full video 761.15-762.45 = r4 201.95-203.25, tracked at
-- 24 fps, screen coordinates): {seconds, x, y}. Its wings flap every 1/12 s.
local MOTH_PATH = {
    { 0.00, 483, 221 }, { 0.04, 489, 219 }, { 0.08, 493, 223 }, { 0.125, 497, 221 }, { 0.17, 501, 213 },
    { 0.21, 503, 211 }, { 0.25, 505, 215 }, { 0.29, 507, 213 }, { 0.33, 507, 205 }, { 0.375, 507, 201 },
    { 0.46, 507, 201 }, { 0.54, 501, 189 }, { 0.58, 499, 191 }, { 0.625, 491, 189 }, { 0.67, 487, 181 },
    { 0.71, 481, 177 }, { 0.75, 477, 181 }, { 0.79, 475, 179 }, { 0.83, 473, 171 }, { 0.875, 473, 169 },
    { 0.96, 473, 171 }, { 1.0, 477, 163 }, { 1.04, 481, 143 }, { 1.3, 486, 124 },
}
function PeteVB:pocketMoth(delay)
    local battle = Game.battle
    battle.timer:after(delay, function()
        local moth = Sprite("effects/moth", MOTH_PATH[1][2], MOTH_PATH[1][3])
        moth:setOrigin(0.5, 0.5)
        moth:setScale(2)
        moth:play(1 / 12, true)
        moth.layer = self.pete.layer + 1
        battle:addChild(moth)
        local t = 0
        battle.timer:during(1.3, function()
            t = t + DT
            for i = 1, #MOTH_PATH - 1 do
                local a, b = MOTH_PATH[i], MOTH_PATH[i + 1]
                if t <= b[1] then
                    local k = (t - a[1]) / (b[1] - a[1])
                    moth:setPosition(a[2] + (b[2] - a[2]) * k, a[3] + (b[3] - a[3]) * k)
                    break
                end
            end
            -- (it fades away as it goes up over his hat)
            if t > 1.0 then moth.alpha = math.max(0, 1 - (t - 1.0) / 0.3) end
        end, function() moth:remove() end)
    end)
end

--- Arranges the set the way the ending opens (part 4, 215.77): the camera on the set, Pete flat
--- on the ground, the party tied up in one bundle. Done the instant the battle closes so the
--- first frame back in the world is already the ending.
function PeteVB:stageEnding(falling)
    local world = Game.world
    if not world or world.pete_bundle then return end
    -- (Kristal only un-hides the world at the start of the next frame, which would leave one
    -- black frame between the battle and the set)
    world.visible = true
    world.active = true
    -- the white screen and silhouettes the intro used to start the battle are still up until the
    -- intro cutscene gets going again next frame: clear them now
    for _, o in ipairs(world.pete_intro_overlays or {}) do
        if not o:isRemoved() then o:remove() end
    end
    world.pete_intro_overlays = nil
    local cam = world.camera
    cam.keep_in_bounds = true
    cam:setPosition(SCREEN_WIDTH / 2, SCREEN_HEIGHT / 2)
    for _, id in ipairs({ "kris", "susie", "ralsei" }) do
        local c = world:getCharacter(id)
        if c then c.visible = false end
    end
    local pete = world:getCharacter("pete")
    if not pete then
        local px, py = world.map:getMarker("pete")
        pete = world:spawnNPC("pete", px or 420, py or 282)
    end
    pete:setPosition(420, 282)
    pete.visible = true
    pete.alpha = 1
    pete.rotation = 0
    if falling then
        -- the end of the fall the battle cut away from; the thud as he lands
        pete:setAnimation("prone_drop")
        world.timer:after(1 / 24, function() Assets.playSound("impact") end)
    else
        pete:setAnimation("prone")
    end
    -- (the three of them keep wriggling in it, like in the battle)
    if self.fight_route then
        -- (nobody got lassoed on this route: the three of them just stand there)
        local spots = { kris = { 186, 262 }, susie = { 221, 272 }, ralsei = { 254, 262 } }
        for id, at in pairs(spots) do
            local c = world:getCharacter(id)
            if c then
                c:setPosition(at[1], at[2])
                c.visible = true
                c:setFacing("right")
            end
        end
        world.pete_ending_at = RUNTIME
        return
    end
    local bundle = Sprite("party/bundle", 225, 280)
    bundle:setOrigin(0.5, 1)
    bundle:setScale(2)
    bundle:play(1 / 6, true)
    world:spawnObject(bundle, "below_ui")
    world.pete_bundle = bundle
    world.pete_ending_at = RUNTIME
end

return PeteVB
