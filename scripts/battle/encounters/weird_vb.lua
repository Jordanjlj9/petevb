-- Weird route, the real fight: VB, part 1 (video 376-717, song ENEMY INSIDE ME). Kris is down on
-- the floor; only the SOUL fights. The story moves on a step each time the right ACT is used
-- (turn 1: anything, turn 2: Friend In Need, then Distract), as in the video; anything else and
-- VB just attacks again. The turns, texts and bubbles are the video's (docs/DIY_GUIDE.md, part 5).
-- The attacks are stand-ins for now (waves/vb_standin.lua): each turn's `wave` names the pattern;
-- replace it with a wave file of its own to match the video.
local Enc, super = Class(Encounter)

local NOTE = "~"

--- VB's bubbles, with his own voice (VOICE_LOOPS.vb in mod.lua)
local function vbSay(cutscene, vb, text)
    return cutscene:battlerText(vb, "[voice:vb]" .. text)
end   -- VB's "humming" bubble before each attack (a music note in the video)

Enc.TURNS = {
    {   -- (381) turn 1
        text = "* Darkness constricts you...[wait:10]\n* [color:yellow]TP[color:reset] Gain reduced outside of\n[color:yellow]FRIEND[color:reset]...",
        after = { "Let's give\nthis studio\none last\ndance.", "A grand\nfinale to\nremember\nby.", NOTE },
        wave = "letters",
    },
    {   -- (419) turn 2: Friend In Need, and the "Friends" are a trick
        text = "* The screen is still burning.",
        need = "friend",
        before = { "Usually I\ndon't grant\nrequests\nlike this.", "But today\nis a new\nday.", "So go on\nthese\n\"Friends\"\nwill do the\ntrick." },
        wave = "friends",
        idle = "...",
    },
    {   -- (468) turn 3: Distract
        text = "* So much talk yet nothing to say.[wait:5]\n* \"Friend In Need\" changed into\n\"???\".",
        need = "distract",
        before = { "What is the\nmeaning of\nthis.\nStop it." },
        slash = true,
        after = { NOTE },
        wave = "horses",
        idle = "...",
    },
    {   -- (516)
        text = "* A wild human has joined the\nbattle.",
        need = "distract",
        before = { "This again?\nWhat do you\nhope to gain\nby doing\nthis?" },
        slash = true,
        after = { "You.\nYou stay out\nof this.", NOTE },
        wave = "puppet",
        idle = "...",
    },
    {   -- (558)
        text = "* The horse flies brought straws to\nstab the small horse with.[wait:5]\n* It was the horse mosquito's idea.",
        need = "distract",
        before = { "Is it just\nme or do I\nhave this\nstrong sense\nof deja vu?" },
        slash = true,
        after = { NOTE },
        wave = "cowboy",
        idle = "...",
    },
    {   -- (602)
        text = "* An odd sense of malice could be\nfelt on that shield.",
        need = "distract",
        before = { "Hey, has no one\never taught you\nthat it's rude\nto stare at a\nstranger?", "Especially when\nthey know that\nyou're there." },
        slash = true,
        after = { "...", "The darkness...", "The darkness...\nWhy am I getting\nthis feeling that\nI've seen it\nbefore.", NOTE },
        wave = "boot",
        idle = "...",
    },
    {   -- (645)
        text = "* Incoherent ramblings stabs behind\nyour back.[wait:5]\n* Coherent laughing stabs your front.",
        need = "distract",
        before = { "At this rate\neven you have\nto realize how\nold this got." },
        slash = true,
        after = { "...", "The darkness...", "The darkness...\nThe darkness...", "So", "Something\nabout it\nbothers me\nso much.", NOTE },
        wave = "spiky",
        idle = "...",
    },
    {   -- (690) the last one: then the darkness, and the flashback
        text = "* The burnt air crackles red with\nfreedom.",
        need = "distract",
        before = { "This feeling...\nThe air...\nThis...\nWorld...", "Yes, it's all\ncoming back to\nme.", "And it all began\nwith-" },
        slash = true,
        finale = true,
        idle = "...",
    },
}

function Enc:init()
    super.init(self)
    self.music = weirdSong("vb")
    self.background = false
    self.vb = self:addEnemy("vb", 514, 300)
    self.stage = 1
    self.lit = false
    self.kris_down = true
    self.asked_friend = false
    self.distracted = false
    self.pattern = "letters"
    self.planned_turn = nil
    self.text = Enc.TURNS[1].text
end

function Enc:getPartyPosition(index)
    -- (video: Kris lying at native 18-62 x 145-160; standing, 45-75 x 115-152)
    return 120, 304
end

function Enc:onBattleInit()
    self.bg_dark = Sprite("weird/vb/bg_dark", 0, 0)
    self.bg_lit = Sprite("weird/vb/bg_lit", 0, 0)
    for _, s in ipairs({ self.bg_dark, self.bg_lit }) do
        s:setScale(2)
        s.layer = BATTLE_LAYERS["bottom"]
        Game.battle:addChild(s)
    end
    self.bg_lit.alpha = 0
end

--- The spotlight coming on (video 395.04-396.3: it flickers, then stays on).
function Enc:flickerLight()
    if self.lit then return end
    self.lit = true
    local steps = { { 0, true }, { 0.08, false }, { 0.29, true }, { 0.5, false }, { 0.67, true }, { 0.75, false }, { 1.25, true } }
    for _, s in ipairs(steps) do
        Game.battle.timer:after(s[1], function()
            self.bg_lit.alpha = s[2] and 1 or 0
            self.vb:light(s[2])
        end)
    end
end

function Enc:setKrisDown(down)
    self.kris_down = down
end

function Enc:update()
    super.update(self)
    local kris = Game.battle and Game.battle.party[1]
    if kris and kris.sprite then
        if self.kris_down then
            if kris.sprite.anim ~= "battle/defeat" then kris:setAnimation("battle/defeat") end
            kris.x, kris.y = 80, 318
        else
            kris.x, kris.y = 120, 304
        end
    end
end

function Enc:getEncounterText()
    local t = Enc.TURNS[math.min(self.stage, #Enc.TURNS)]
    return t.text
end

--- Works out this turn (once): whether the story moves on, and which attack comes.
function Enc:planTurn()
    local turn = Game.battle.turn_count
    if self.planned_turn == turn then return self.plan end
    self.planned_turn = turn
    local t = Enc.TURNS[self.stage]
    local met = not t.need or (t.need == "friend" and self.asked_friend) or (t.need == "distract" and self.distracted)
    self.plan = { turn = t, met = met }
    if met then
        self.pattern = t.wave or self.pattern
    end
    self.asked_friend, self.distracted = false, false
    return self.plan
end

function Enc:getDialogueCutscene()
    local plan = self:planTurn()
    local vb = self.vb
    return function(cutscene)
        local t = plan.turn
        if not plan.met then
            vbSay(cutscene, vb, t.idle or "...")
            return
        end
        if t.need == "friend" then vb:unlockDistract() end
        for _, line in ipairs(t.before or {}) do vbSay(cutscene, vb, line) end
        if t.slash then
            -- the lights go: only the SOUL in the dark, and Kris is up and swinging
            local black = Rectangle(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
            black:setColor(0, 0, 0)
            black.layer = BATTLE_LAYERS["above_battlers"]
            Game.battle:addChild(black)
            cutscene:wait(1.4)
            black:remove()
            vb:xslash(cutscene)
        end
        if t.finale then
            self:endPart(cutscene)
            return
        end
        for _, line in ipairs(t.after or {}) do vbSay(cutscene, vb, line) end
        self.stage = math.min(self.stage + 1, #Enc.TURNS)
    end
end

function Enc:getNextWaves()
    self:planTurn()
    -- a turn's own attack once it's been built (waves/vb_<name>.lua), else the stand-in
    if Registry.getWave("vb_" .. self.pattern) then
        return { "vb_" .. self.pattern }
    end
    return { "vb_standin" }
end

--- (711-717) Black, "THE DARKNESS", and out to the flashback.
function Enc:endPart(cutscene)
    local black = Rectangle(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
    black:setColor(0, 0, 0)
    black.layer = BATTLE_LAYERS["above_battlers"]
    Game.battle:addChild(black)
    if Game.battle.music then Game.battle.music:stop() end
    cutscene:wait(1.0)
    vbSay(cutscene, self.vb, "THE DARKNESS")
    cutscene:wait(0.5)
    self.part_done = true
    black.layer = 100000
    Game.battle.timer:after(1 / 30, function() Game.battle:returnToWorld() end)
    cutscene:wait(1)
end

function Enc:onActionsEnd()
    return false
end

return Enc
