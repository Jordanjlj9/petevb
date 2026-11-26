local PeteVB, super = Class(Encounter)

function PeteVB:init()
    super.init(self)

    self.text = "* Bullseye!"

    -- TODO: add the fight's music to assets/music and put its name here.
    self.music = nil

    -- The video keeps Pete's set visible behind the battle instead of the purple grid.
    self.background = false

    self:addEnemy("pete_vb", 500, 240)
end

return PeteVB
