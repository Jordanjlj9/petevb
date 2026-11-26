-- Pete n VB, battle side. Stats, ACTs and waves are placeholders until the
-- rest of the fight (after the intro) is recorded and transcribed.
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

    self.waves = {
        "pete_quickdraw",
        "pete_crossfire",
    }

    self.dialogue = {
        "Draw, partner!",
        "Smile for the camera!",
    }

    self.check = "AT 10 DF 0\n* A cancelled cartoon cowboy.\n* VB rides along on his back."

    self.text = {
        "* Pete twirls his revolver.",
        "* VB stares from Pete's back.",
        "* The boom mic sways overhead.",
    }
    self.low_health_text = "* Pete's grip on his revolver\nis shaking."

    -- TODO: the video shows a "distraction" mechanic around 5:48. Replace this with how it really works.
    self:registerAct("Distract", "Throw\nhim off")
end

function PeteVB:onAct(battler, name)
    if name == "Distract" then
        self:addMercy(5)
        self.dialogue_override = "Huh?! Where'd ya-"
        return "* You waved at the camera.\n* Pete got distracted!"
    end
    return super.onAct(self, battler, name)
end

return PeteVB
