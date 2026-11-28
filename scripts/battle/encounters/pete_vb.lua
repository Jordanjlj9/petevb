-- The Pete n VB fight, scripted turn by turn from the fight recording.
--
-- Turn 1  "* Bullseye!"                    -> Ralsei/Pete talk -> "Lock and loaded." (green SOUL + shield)
-- Turn 2  "* The lack of color..."         -> Susie/Pete/Ralsei argue -> "IT'S MY BOOT!" (boot attack)
-- Turn 3  "* Pete suplexes a ... cactus"   -> Ralsei pleads, Pete reloads -> "holes into ya!" (riders + crosshair)
-- Turn 4  Susie's idea: "Empty Cylinder" (QTE), Ralsei learns it, Kris gets "Distract".
-- Turns 4-8 ("distract turns", table DTURNS below): Kris distracts, Susie and Ralsei each empty the
--         cylinder (Pete reacts before each), Pete's comeback, then his attack:
--         VB's "YEEEE-HAW", the marionette horse, "make some noise", the quick-draw.
-- After turn 8 the recordings stop (see TODOs).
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

-- The first turn can't start before the "Bullseye!" reel has played (7.9-8.8 s), like the video:
-- if the actions are picked sooner, they go through as soon as the desert set is up.
local function holdUntilReel(enc, battle)
    local orig = battle.processCharacterActions
    battle.processCharacterActions = function(b, ...)
        local bg = b.background
        if bg and bg.t and bg.t < 8.8 then
            enc.held_actions = true
            return
        end
        return orig(b, ...)
    end
end

function PeteVB:createBattleDarkener()
    return Game.battle:addChild(PeteDarkener())
end

function PeteVB:onBattleInit()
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
    local turn = Game.battle.turn_count
    if turn == 2 then
        return "* The lack of color gives you a headache."
    elseif turn == 3 then
        return "* Pete suplexes a comically large\ncactus out of anger."
    end
    local d = self:getDTurn()
    if d then return d.flavor end
    return "* The air crackles with freedom."
end

function PeteVB:onTurnStart()
    -- Make sure Pete is back to normal after an attack
    self.pete:setAnimation("idle")
    self.pete:setColor(1, 1, 1)
    self.empty_this_turn = false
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
    if not self.finale_done then return end
    Game:setFlag("petevb_fight_done", true)
    local function start()
        if Game:getFlag("petevb_ending_started") then return end
        if Game.world:hasCutscene() then
            Game.world.timer:after(1 / 30, start)
            return
        end
        Game:setFlag("petevb_ending_started", true)
        Game.world:startCutscene("pete_ending", "start")
    end
    Game.world.timer:after(1 / 30, start)
end

function PeteVB:update()
    super.update(self)
    local battle = Game.battle
    if self.held_actions and battle.background and battle.background.t >= 8.8 then
        self.held_actions = nil
        battle:processCharacterActions()
    end
    -- the TP bar reads 0% for the whole fight in every recording (no TP from grazing or ACTs)
    if Game.tension ~= 0 then Game:setTension(0) end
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
    if turn == 1 then return { "pete_lockandloaded" } end
    if turn == 2 then return { "pete_boot" } end
    if turn == 3 then return { "pete_holes" } end
    local d = self:getDTurn()
    if d and d.wave then return { d.wave } end
    -- Only reachable if the distract turns are skipped somehow: go straight to the finale
    return { "pete_finale" }
end

---------------------------------------------------------------------------
-- Helpers
---------------------------------------------------------------------------

local function party(id) return Game.battle:getPartyBattler(id) end

--- Party member speech bubble (to the right of them, tail pointing back at them)
local function say(cutscene, id, text)
    local b = party(id)
    if b then cutscene:battlerText(b, text, { right = true }) end
end

local function pete_say(cutscene, text)
    cutscene:battlerText(Game.battle.encounter.pete, text)
end

--- Textbox line with a portrait. The video uses a smaller, proportional font for these.
local function talk(cutscene, text, face, who)
    cutscene:text(text, face, who, { font = { "main", 24 } })
end

local function goDark(pete)
    Game.battle.encounter.dark_line = true
    Game.battle:darken()
    pete:setAnimation("dark")
end

---------------------------------------------------------------------------
-- Enemy-turn dialogue
---------------------------------------------------------------------------

function PeteVB:getDialogueCutscene()
    local turn = Game.battle.turn_count
    local pete = self.pete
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
            pete:setAnimation("aim")
            cutscene:shakeCamera(4)
            pete_say(cutscene, "[font:main_mono,32]SHUT UP")
            pete_say(cutscene, "I don't\nwant to\nhear it.")
            say(cutscene, "susie", "YOU DON'T\nHAVE TO\nSCREAM IT\nINTO MY EAR!")
            pete:setAnimation("idle")
            say(cutscene, "ralsei", "Can't we\njust talk\nabout it?")
            pete:setAnimation("talk")
            pete_say(cutscene, "You just\ncan't stop\ntalking,\ncan you?")
            goDark(pete)
            pete_say(cutscene, "There's something\non your face...\nIT'S MY BOOT!")
        end
    elseif turn == 3 then
        return function(cutscene)
            say(cutscene, "ralsei", "Please, Pete!")
            say(cutscene, "ralsei", "Things don't\nhave to end\nlike this!")
            pete:setAnimation("reload")
            Game.battle:addChild(PopText("CLICK!", pete.x - 110, pete.y - 90, { 0.6, 0.6, 0.6 }, 14, 1.2, -0.2))
            Assets.playSound("locker")
            say(cutscene, "ralsei", "I just know\ndeep in your\nheart that\nyou still-")
            pete:setAnimation("idle")
            say(cutscene, "ralsei", "Aaaaaaaand\nthat's you\nignoring\nme...")
            goDark(pete)
            pete_say(cutscene, "Let's put some\nholes into ya!")
        end
    end
    local d = self:getDTurn()
    if d then
        return function(cutscene)
            if d.standup then
                -- (103.3) he straightens up, twirls the lasso and stands tall, then talks
                pete:setAnimation("standup")
                cutscene:wait(12 / 14 + 1.0)
                pete:setAnimation("talk")
                pete_say(cutscene, d.comeback)
                -- (108.8) the lasso throw that starts the finale
                pete:setAnimation("lasso")
                cutscene:wait(10 / 14)
                return
            end
            self:peteLine(cutscene, d.comeback)
            pete:setAnimation("idle")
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

local DTURNS = {
    {   -- turn 4
        flavor = "* The cactus suplexes him back.",
        susie = "What the\nhell are\nyou doing.\nStop that.",
        ralsei = "Quit it.",
        comeback = "Ooooh why\nI oughta.",
        dark = "A friend for a\nfriend, let them\nhave some fun!",
        wave = "pete_yeehaw",
    },
    {   -- turn 5
        flavor = "* Pete tries to stomp his feet, but ends\nup tap dancing instead.",
        susie = "Again with\nthis??",
        ralsei = "Hands off!",
        comeback = "Of course\nyou know\nthis means\nwar!",
        dark = "Onwards my steed!\nLet's reach new\nhorizons!",
        wave = "pete_horse",
    },
    {   -- turn 6
        flavor = "* Pete's bullets grew legs and ran away.",
        susie = "Are you\ntrying to\ntell me\nsomething?",
        ralsei = "What a\nwaste of\nenergy.",
        comeback = "And a waste\nof time!",
        dark = "Let's make some\nnoise!",
        wave = "pete_noise",
    },
    {   -- turn 7
        flavor = "* The bullets are having a good game of\nblack jack. The green one is losing.",
        susie = "This is\ngetting old\nreal fast.",
        ralsei = "What in\ntarnation.",
        comeback = "That's\nenough out\nof you.",
        dark = "I'm a-givin' ya\none second to\ndraw a gun!",
        wave = "pete_draw",
    },
    {   -- turn 8
        flavor = "* The air crackles with freedom.",
        susie = "Are y'all\nseeing\nwhat I'm\nseeing?",
        ralsei = "*Unintelli-\ngible\ngrumbling*",
        comeback = "*GRUMBLE\nGRUMBLE*",
        dark = "Tighten your\nboots, things'll\nget ugly.",
        wave = "pete_bootstomp",
    },
    {   -- turn 9 (part 4, 34-76): he just stares and says nothing
        flavor = "* Pete wasn't actually grumbling, he\njust said \"GRUMBLE\" out loud.",
        susie = "...",
        ralsei = "...",
        comeback = "...",
        dark = "Ready. Aim. FIRE!",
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

--- The distract-turn data for the current turn (turns 4-8), or nil.
function PeteVB:getDTurn()
    if not self.cylinder_unlocked and Game.battle.turn_count < 4 then return nil end
    return DTURNS[math.min(Game.battle.turn_count - 3, #DTURNS)]
end

--- A Pete line; right after a cylinder was emptied he reloads ("6/6" + CLICK!) while saying it.
function PeteVB:peteLine(cutscene, text)
    local pete = self.pete
    if self.reload_next then
        self.reload_next = false
        pete:setAnimation("unstare")
        Assets.playSound("locker")
        Game.battle:addChild(PopText("6/6", pete.x - 64, pete.y - 96, { 0.75, 0.75, 0.75 }, 28, 1.6))
        Game.battle:addChild(PopText("CLICK!", pete.x - 70, pete.y - 54, { 0.7, 0.7, 0.7 }, 14, 1.2, -0.15))
    end
    pete_say(cutscene, text)
end

---------------------------------------------------------------------------
-- Turn 4 opener: Susie's idea (fight video ~1:48-2:50)
---------------------------------------------------------------------------

function PeteVB:discovery(cutscene)
    local pete = self.pete
    talk(cutscene, "* I don't know about you guys, but\nI'm starting to think our words\nwon't reach jack here.", "annoyed", "susie")
    talk(cutscene, "* There have to be some way to\nreach him before his bullets\nreach us!", "concern", "ralsei")
    talk(cutscene, "* Wait, WAIT![wait:5]\n* THAT'S IT!", "teeth_smile", "susie")
    cutscene:text("* Susie's [color:#ff80ff]S-Action[color:reset] changed into\n\"Empty Cylinder\".")
    self:setXAction("susie", "Empty Cylinder", "Wonder if\nI can eat\nthese?")

    -- Susie goes for it right away
    pete_say(cutscene, "Wait, what\nthe hell\nare you\ndoing?!")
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

    talk(cutscene, "* Ohhh I see!", "surprise_smile", "ralsei")
    talk(cutscene, "* By emptying his cylinder\nthen he'll eventually be out of\nammunition!", "smile", "ralsei")
    talk(cutscene, "* There's just one little issue.", "annoyed", "susie")
    talk(cutscene, "* I only managed to do it when he\nhad his guard down.", "annoyed_down", "susie")
    talk(cutscene, "* So I need Kris to distract him,\njust so me and Ralsei can empty\nhis cylinder without problem.", "smirk", "susie")
    cutscene:text("* Susie forced Ralsei to learn\n\"empty cylinder\".")
    talk(cutscene, "* Wait huh, me??", "surprise_neutral", "ralsei")
    -- TODO: this Ralsei line is cut off in the recording ("I'm pretty good at di...").
    talk(cutscene, "* I'm pretty good at di-", "small_smile_side", "ralsei")
    pete:setAnimation("aim")
    pete_say(cutscene, "I'm getting\nreal tired\nof you two\ntalking!")
    say(cutscene, "susie", "DAMN!!\nGIVE US A\nMINUTE!")
    pete:setAnimation("idle")
    talk(cutscene, "* Listen Ralsei, trust me and\nfollow my lead!", "smile", "susie")
    talk(cutscene, "* You and I can do this dude!", "teeth_smile", "susie")
    talk(cutscene, "* ...", "pensive", "ralsei")
    talk(cutscene, "* Alright Susie, let's empty\nthat cylinder!", "determined", "ralsei")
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
    end
    self.reload_next = true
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
    local d = self:getDTurn() or DTURNS[1]
    local reloading = self.reload_next
    self:peteLine(cutscene, d[who] or "Quit it.")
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
    local function play(seq)
        if handle then Game.battle.timer:cancel(handle) end
        handle = Game.battle.timer:script(function(wait)
            for _, st in ipairs(seq) do
                pose(st[1])
                if st[2] > 0 then wait(st[2]) end
            end
        end)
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
    cutscene:wait(1.0)
    pete:setAnimation("talk")
    pete_say(cutscene, "ENOUGH!!")
    -- (177.7) he lassos the three of them into one bundle
    pete:setAnimation("lasso")
    Assets.playSound("whip_throw_only")
    cutscene:wait(10 / 14)
    local susie = party("susie")
    local bx, by = 0, 0
    if susie then bx, by = 225, susie.y end
    local bundle = Sprite("party/bundle_1", bx, by)
    bundle:setOrigin(0.5, 1)
    bundle:setScale(2)
    bundle.layer = BATTLE_LAYERS["battlers"] + 1
    battle:addChild(bundle)
    bundle:play(1 / 10, false)
    for _, b in ipairs(battle.party) do b.visible = false end
    Assets.playSound("whip_crack_only")
    self.bundle = bundle
    cutscene:wait(0.8)
    pete:setAnimation("talk")
    cutscene:wait(1.0)
    pete:setAnimation("aim")
    pete_say(cutscene, "That attack\nwas nothing!\nI have one\nmore in me!")
    pete_say(cutscene, "Say your\nprayers,\nLightners!")
    pete_say(cutscene, "FOR DESTINY\nAWAITS!!!")
    -- (188.8) the screen goes dark, he aims at them... and a little BANG! flag pops out
    goDark(pete)
    pete:setAnimation("dark_aim")
    cutscene:wait(3.25)
    -- (191.8) he fires straight up and holds the gun up
    pete:setAnimation("dark_shootup")
    Assets.playSound("noise")
    cutscene:wait(3.0)
    cutscene:battlerText(susie or battle.party[1], "Are we...\nDead yet?", { right = true })
    -- (199) BANG! ...it's a flag gun
    Game.battle:addChild(PopText("BANG!", pete.x - 60, pete.y - 200, { 1, 1, 1 }, 14, 2.4))
    cutscene:wait(2.5)
    pete:setAnimation("dark_bang")
    cutscene:wait(2.5)
    cutscene:battlerText(susie or battle.party[1], "Got anything\nelse up your\nsleeve?", { right = true })
    pete_say(cutscene, "...")
    pete_say(cutscene, "I don't.\nI'm fresh\nout of\nideas...")
    -- (214) he drops it and falls flat
    pete:setAnimation("dark_drop")
    cutscene:wait(2.0)
    -- straight back to the set (no battle transition, so Kristal won't call onReturnToWorld
    -- itself); the ending starts once the intro cutscene that started the battle resumes
    self:onReturnToWorld({})
    battle:returnToWorld()
end

return PeteVB
