-- Pete n VB, battle side. ACTs and X-Actions follow the fight video:
--   Kris:   Check / Reason / Intervention (with Susie + Ralsei); later Reason becomes Distract
--   Susie:  "Reason" S-Action, later "Empty Cylinder"
--   Ralsei: "Reason" R-Action, later "Empty Cylinder"
local PeteVB, super = Class(EnemyBattler)

function PeteVB:init()
    super.init(self)

    self.name = "Pete n VB"
    self:setActor("pete_vb_battle")

    self.max_health = 3000
    self.health = 3000
    self.attack = 10
    self.defense = 0
    self.money = 0
    self.spare_points = 0

    self.waves = {}
    self.dialogue = {}
    self.dialogue_offset = { 0, -30 }

    -- TODO: the Check text is never shown in the recordings.
    self.check = "AT 10 DF 10\n* A cancelled cartoon cowboy.\n* VB rides along on his back."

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

local function finishSilently()
    local action = Game.battle:getCurrentAction()
    if action then Game.battle:finishAction(action) end
end

function PeteVB:onAct(battler, name)
    local who = battler.chara.id

    if name == "Reason" then
        -- Everyone reasoning shows one shared line, like the video
        if self.reason_shown then
            finishSilently()
            return
        end
        self.reason_shown = true
        return "* You tried to reason with the upset\ncowboy.\n* He seems to not care what you\nhave to say."

    elseif name == "Intervention" then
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
