-- Battle sprite for Pete n VB (official sheet by PootStablook/PooterStapot).
-- Offsets line every pose up on his feet. "dark" poses are the black-with-white-outline
-- versions used while the screen is dark during his attacks.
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
        ["idle"]       = { "idle", 0.12, true },
        ["talk"]       = { "talk", 0.12, true },
        ["talk_b"]     = { "talk_b", 0.12, true },
        ["aim"]        = { "aim", 0.12, true },
        ["reload"]     = { "reload", 0.08, false },
        ["shoot"]      = { "shoot", 0.07, false },
        ["dark"]       = { "dark", 0.12, true },
        ["dark_shoot"] = { "dark_shoot", 0.07, false },
        ["hurt"]       = { "hurt", 1, false },
        ["spared"]     = { "spared", 1, false },
    }
    self.offsets = {
        ["talk"]       = { 2, -4 },
        ["talk_b"]     = { 2, -4 },
        ["aim"]        = { -30, -5 },
        ["reload"]     = { -22, -5 },
        ["shoot"]      = { -45, -16 },
        ["dark_shoot"] = { -43, -16 },
        ["hurt"]       = { 6, -4 },
        ["spared"]     = { 2, -4 },
    }
end

return actor
