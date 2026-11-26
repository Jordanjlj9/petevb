-- Overworld Pete n VB. Sprites cut from the official sheet by PootStablook/PooterStapot.
-- Offsets line every sprite set up on Pete's feet.
local actor, super = Class(Actor, "pete")

function actor:init()
    super.init(self)

    self.name = "Pete n VB"

    self.width = 55
    self.height = 77
    self.hitbox = { 8, 60, 39, 17 }
    self.color = { 1, 1, 1 }

    self.path = "npcs/pete"
    self.default = "walk"

    self.voice = nil

    self.animations = {
        ["back_idle"] = { "back_idle", 0.2, true },
        ["turn"]      = { "turn", 0.1, false },
        ["shoot"]     = { "shoot", 0.08, false },
        ["crouch"]    = { "crouch", 0.15, true },
        ["talk"]      = { "talk", 0.15, true },
        ["talk_b"]    = { "talk_b", 0.15, true },
        ["aim"]       = { "aim", 0.15, true },
    }

    self.offsets = {
        ["walk/down"]  = { 0, 0 },
        ["walk/up"]    = { 0, 0 },
        ["walk/left"]  = { 4, 1 },
        ["walk/right"] = { 4, 1 },
        ["back_idle"]  = { 1, -1 },
        ["turn"]       = { 5, -1 },
        ["shoot"]      = { -53, -9 },
        ["crouch"]     = { -8, 7 },
        ["talk"]       = { -6, 3 },
        ["talk_b"]     = { -6, 3 },
        ["aim"]        = { -38, 2 },
    }
end

return actor
