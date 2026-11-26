-- Battle sprite for Pete n VB. PLACEHOLDER art in assets/sprites/enemies/pete_vb.
local actor, super = Class(Actor, "pete_vb_battle")

function actor:init()
    super.init(self)

    self.name = "Pete n VB"
    self.width = 80
    self.height = 112
    self.color = { 1, 1, 1 }

    self.path = "enemies/pete_vb"
    self.default = "idle"

    self.animations = {
        ["idle"] = { "idle", 0.4, true },
        ["hurt"] = { "hurt", 1, false },
        ["spared"] = { "spared", 1, false },
    }
    self.offsets = {}
end

return actor
