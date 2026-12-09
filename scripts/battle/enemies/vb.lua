-- VB (weird route, the real fight, video 376-717). On the stage in the dark; lit once Check's
-- second line comes up. ACTs as in the video: Check, X-Slash (greyed: TP gain is cut), Friend In
-- Need (turn 2), which after it's used turns into Distract ("Catch me if you can."). Distract is
-- what moves the story on: VB watches the SOUL fly around, the lights go, and Kris X-Slashes him.
-- His HP goes 100% -> 87% -> 74% -> ... (3 hits of ~529 each time).
local VB, super = Class(EnemyBattler)

function VB:init()
    super.init(self)
    self.name = "VB"
    -- (the sprite: assets/sprites/weird/vb/vb_idle.png, cut from the video at 470.0)
    self.width, self.height = 86, 130
    self.max_health = 12200
    self.health = 12200
    self.attack = 1
    self.defense = 0
    self.money = 0
    self.spare_points = 0
    self.tired = false
    self.disable_mercy = true
    self.dialogue_offset = { 14, 2 }
    self.check = { "* VB - The purest form of darkness\nclouded with fury towards the world.",
        "* A being who will live as he died.\n* A [color:yellow]FRIEND[color:reset] on the inside." }
    self.text = {}
    self:registerAct("X-Slash", "Physical\ndamage", nil, 25)
    self:registerAct("Friend In Need", "Need a\nhand? =)")
end

function VB:onAdd(parent)
    super.onAdd(self, parent)
    if not self.look then
        self.look = Sprite("weird/vb/vb_idle", 0, 0)
        self:addChild(self.look)
        self.look.alpha = 0     -- (unlit until Check's second line)
    end
end

function VB:light(on)
    self.look.alpha = on and 1 or 0
end

--- After Friend In Need has been used it's "???" -> Distract.
function VB:unlockDistract()
    for i, act in ipairs(self.acts) do
        if act.name == "Friend In Need" then
            self.acts[i] = { character = nil, name = "Distract", description = "Catch me\nif you can.",
                party = {}, tp = 0, highlight = nil, short = false, icons = nil, color = nil }
        end
    end
end

function VB:onAct(battler, name)
    local enc = Game.battle.encounter
    if name == "Check" then
        if enc.lit then
            return { "* VB - The purest form of darkness\nclouded with fury towards the world.",
                "* A being who will live as he died.\n* A [color:yellow]FRIEND[color:reset] on the inside." }
        end
        -- (the first time: the spotlight flickers on as the second line starts, video 395.0-396.3)
        Game.battle:startActCutscene(function(cutscene)
            cutscene:text("* VB - The purest form of darkness\nclouded with fury towards the world.")
            cutscene:text("* A being who will live as he died.[wait:5][func:light]\n* A [color:yellow]FRIEND[color:reset] on the inside.",
                { functions = { light = function() enc:flickerLight() end } })
        end)
        return
    elseif name == "X-Slash" then
        return "* But your TP was too low."
    elseif name == "Friend In Need" then
        enc.asked_friend = true
        return "* You kindly ask the floating head to\nrestore your TP."
    elseif name == "Distract" then
        enc.distracted = true
        if enc.stage >= #enc.TURNS then
            return { "* You flew around like an annoying insect.", "* VB couldn't help but watch...?" }
        end
        return { "* You flew around like an annoying insect.",
            "* VB couldn't help but watch how annoying it is." }
    end
    return super.onAct(self, battler, name)
end

--- (he's a plain sprite, not an actor)
function VB:getActiveSprite() return self.look end
function VB:onHurtEnd() if self.look then self.look:stopShake() end end
function VB:toggleOverlay() end

--- (just the shake when hit)
function VB:onHurt(damage, battler)
    if self.look then self.look:shake(9, 0, 1, 2 / 30, true) end
end

--- Kris's X-Slash: three hits, never enough to finish him here.
function VB:xslash(cutscene)
    local kris = Game.battle.party[1]
    local enc = Game.battle.encounter
    enc:setKrisDown(false)
    kris:setAnimation("battle/attack")
    for i, dmg in ipairs({ 529, 531, 525 }) do
        Assets.playSound("laz_c")
        local amount = math.min(dmg, self.health - 1)
        self:hurt(amount, kris)
        cutscene:wait(0.22)
    end
    cutscene:wait(0.4)
    kris:setAnimation("battle/idle")
end

return VB
