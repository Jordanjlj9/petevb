-- Battle sprite for Pete n VB (from the official sheet by PootStablook/PooterStapot).
local actor, super = Class(Actor, "pete_vb_battle")

function actor:init()
    super.init(self)

    self.name = "Pete n VB"
    self.width = 61
    self.height = 70
    self.color = { 1, 1, 1 }

    self.path = "enemies/pete_vb"
    self.default = "idle"

    self.animations = {
        ["idle"] = { "idle", 0.15, true },
        ["hurt"] = { "hurt", 1, false },
        ["spared"] = { "spared", 1, false },
    }
    self.offsets = {
        ["hurt"] = { 2, -4 },
        ["spared"] = { 2, -4 },
    }
end

return actor
