-- Pete n VB, battle side. ACTs and X-Actions follow the fight video:
--   Kris:   Check / Reason / Intervention (with Susie + Ralsei); later Reason becomes Distract
--   Susie:  "Reason" S-Action, later "Empty Cylinder"
--   Ralsei: "Reason" R-Action, later "Empty Cylinder"
local PeteVB, super = Class(EnemyBattler)

PETE_CHECK_AT = "AT 13 DF 3"

function PeteVB:init()
    super.init(self)

    self.name = "Pete n VB"
    self:setActor("pete_vb_battle")

    -- (Chapter 3 boss numbers: Tenna is HP 5500 / AT 13 / DF 0. Pete's a smaller show, but he's
    -- tougher to hit: his hat brim and VB soak up a little of every blow.)
    self.max_health = 4200
    self.health = 4200
    self.attack = 13
    self.defense = 3
    self.money = 250
    self.spare_points = 0
    -- TIRED (and so open to Ralsei's Pacify) only when he's nearly beaten: 15% HP, not Kristal's 50%
    self.tired_percentage = 0.15

    self.waves = {}
    self.dialogue = {}
    self.dialogue_offset = { 0, -30 }

    -- (the recordings never CHECK him, so the text is new)
    self.check = PETE_CHECK_AT .. "\n* A cancelled cartoon cowboy.\n* VB rides along on his back."

    self.text = {}

    self:registerAct("Reason")
    self:registerAct("Intervention", "", { "susie", "ralsei" })

    -- Per-turn bookkeeping
    self.reason_shown = false
    self.distracted = false
end

function PeteVB:onTurnStart()
    self.reason_shown = false
    self.distracted = false
    -- CHECK says a bit more as the fight goes on
    local enc = Game.battle.encounter
    local base = PETE_CHECK_AT .. "\n* A cancelled cartoon cowboy.\n* VB rides along on his back."
    if self.mercy >= 60 then
        self.check = PETE_CHECK_AT .. "\n* He's running low on patience.\n* And bullets."
    elseif enc and enc.cylinder_unlocked then
        self.check = PETE_CHECK_AT .. "\n* A cancelled cartoon cowboy.\n* Empty his cylinder while he's\ndistracted!"
    else
        self.check = base
    end
end

-- INTERVENTION: everyone sits in a circle (new, the recordings never use it)
PETE_INTERVENTIONS = {
    {
        { "* Everyone sits in a circle." },
        { "* Mr. Pete... we're all worried\nabout you.", "concern", "ralsei" },
        { "* Yeah. You look like crap, man.", "smirk", "susie" },
        { "* Pete pretends he can't hear you." },
    },
    {
        { "* Everyone sits in a circle." },
        { "* Okay, who brought the snacks?", "teeth_smile", "susie" },
        { "* Susie, this is an INTERVENTION!", "surprise_neutral", "ralsei" },
        { "* Pete's ear twitched." },
    },
    {
        { "* Everyone sits in a circle." },
        { "* It's okay to be angry,\nMr. Pete.", "smile", "ralsei" },
        { "* ...But maybe stop SHOOTING at us??", "annoyed", "susie" },
        { "* Pete spun his gun. He's listening.\n* Kind of." },
    },
}

PETE_REASON = {
    all = {
        "* You tried to reason with the upset\ncowboy.\n* He seems to not care what you have to say.",
        "* Everyone talked at once.\n* Pete talked louder.",
        "* You all tried to reason with Pete.\n* He pulled his hat down over his ears.",
        "* The three of you made a very good\npoint.\n* Pete pretended to yawn.",
    },
    kris = {
        "* You tried to reason with Pete.\n* He covered his ears and hummed.",
        "* You told Pete there's still time\nto put the gun down.\n* He spun it instead.",
        "* You reasoned with Pete.\n* VB nodded. Pete didn't.",
    },
    susie = {
        "* Susie told Pete to knock it off.\n* Pete told her to knock it off.",
        "* Susie tried reasoning.\n* It came out as yelling.",
        "* Susie said something nice.\n* She looks like it hurt.",
    },
    ralsei = {
        "* Ralsei tried to reason with Pete.\n* Pete tipped his hat... at the\nfloor.",
        "* Ralsei offered Pete a cup of tea.\n* Pete shot the teacup.",
        "* Ralsei gently asked Pete to talk\nabout his feelings.\n* Pete holstered nothing.",
    },
    two = {
        "* {a} and {b} tried to reason with\nPete.\n* He's not having it.",
        "* {a} and {b} talked Pete's ear off.\n* He only has the one hat to hide\nunder.",
    },
}

--- Who chose Reason this turn (ACT or S/R-Action), and the line for it.
function PeteVB:reasonText()
    -- (Kristal empties its action list as the actions start, so go by the turn log the
    -- encounter took when they did)
    local who = {}
    for _, a in ipairs(Game.battle.encounter.turn_log or {}) do
        if a.name == "Reason" and a.who then
            local chara = Game:getPartyMember(a.who)
            who[a.who] = chara and chara:getName() or a.who
        end
    end
    local ids = {}
    for _, id in ipairs({ "kris", "susie", "ralsei" }) do if who[id] then table.insert(ids, id) end end
    local key = (#ids >= 3 and "all") or (#ids == 2 and "two") or ids[1] or "kris"
    self.reason_count = self.reason_count or {}
    self.reason_count[key] = (self.reason_count[key] or 0) + 1
    local lines = PETE_REASON[key]
    local line = lines[((self.reason_count[key] - 1) % #lines) + 1]
    if key == "two" then
        line = line:gsub("{a}", who[ids[1]]):gsub("{b}", who[ids[2]])
    end
    return line
end

--- Swap Kris's "Reason" for "Distract" (after Susie works out the cylinder plan).
function PeteVB:unlockDistract()
    for i, act in ipairs(self.acts) do
        if act.name == "Reason" then
            table.remove(self.acts, i)
            break
        end
    end
    -- Keep "Distract" where "Reason" was (between Check and Intervention)
    local distract = {
        ["character"] = nil, ["name"] = "Distract", ["description"] = "",
        ["party"] = {}, ["tp"] = 0, ["short"] = false,
    }
    table.insert(self.acts, 2, distract)
end

--- MERCY can't reach 100 before the Grand Finale (it starts when MERCY is about to get there).
function PeteVB:addMercy(amount)
    local enc = Game.battle and Game.battle.encounter
    if amount > 0 and enc and not enc.finale_done and self.mercy + amount > 99 then
        amount = 99 - self.mercy
        if amount <= 0 then return end
    end
    return super.addMercy(self, amount)
end

local function finishSilently()
    local action = Game.battle:getCurrentAction()
    if action then Game.battle:finishAction(action) end
end

--- He can't be beaten down: the fight only ends with the Grand Finale, so however hard you hit him
--- he hangs on with 1 HP (otherwise fighting him would end the battle and skip the ending).
function PeteVB:checkHealth(on_defeat, amount, battler)
    if self.health <= 0 then
        self.health = 1
        -- FIGHT route: beaten before the Grand Finale, the show ends right after this turn's
        -- attacks (see the encounter's fightRouteEnd). Not in attack practice.
        local enc = Game.battle and Game.battle.encounter
        if enc and not enc.practice and not enc.finale_done and not enc.fight_route then
            enc.fight_route = true
        end
    end
end

--- Pacify on a TIRED Pete: he dozes off and the show ends there (PACIFY route, the encounter's
--- pacifyRouteEnd). Anything else spares as usual.
function PeteVB:spare(pacify)
    local enc = Game.battle and Game.battle.encounter
    if pacify and enc and enc.id == "pete_vb" and not enc.practice and not enc.finale_done then
        enc.pacify_route = true
        return
    end
    return super.spare(self, pacify)
end

function PeteVB:onAct(battler, name)
    local who = battler.chara.id

    if name == "Reason" then
        -- One line for everyone who reasons this turn: the video's line when all three do it the
        -- first time; otherwise depending on who tried (new lines, a different one each time)
        if self.reason_shown then
            finishSilently()
            return
        end
        self.reason_shown = true
        return self:reasonText()

    elseif name == "Intervention" then
        -- (full video 181.5-184.5 and 251-254) the video's line, all three in their ACT poses;
        -- the turn's own lines follow. Past the recording's turns (the second time round the
        -- attacks and later) a little talk comes after them (new: the recordings stop there).
        local enc = Game.battle.encounter
        local _, round = enc:getDTurn()
        if round and round > 0 then
            self.interventions = (self.interventions or 0) + 1
            local scenes = PETE_INTERVENTIONS
            local scene = scenes[((self.interventions - 1) % #scenes) + 1]
            enc.pending_intervention = { unpack(scene, 2) }
        end
        return "* Everyone sits in a circle."

    elseif name == "Distract" then
        self.distracted = true
        -- Pete can't help but stare (video: open mouth, then the stare he holds)
        self:setAnimation("stare")
        -- Kris's distraction dance (Fun Gang sheet)
        if battler.sprite then
            battler.sprite:setCustomSprite("party/kris_dance", 0, 0)
            battler.sprite:play(0.1, true)
        end
        return "* Kris performed a distraction dance!\n* Pete couldn't help but notice it."

    elseif name == "Stop practice" then
        -- (attack practice from the title menu) back to the menu
        Game.battle:startActCutscene(function(cutscene)
            cutscene:text("* That's enough practice for now.")
            Game.battle:returnToWorld()
        end)
        return

    elseif name == "Empty Cylinder" then
        local enemy = self
        Game.battle:startActCutscene(function(cutscene)
            Game.battle.encounter:emptyCylinder(cutscene, who, enemy)
        end)
        return
    end

    return super.onAct(self, battler, name)
end

return PeteVB
