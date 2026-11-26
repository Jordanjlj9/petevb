-- Overworld Pete n VB. Sprites in assets/sprites/npcs/pete are PLACEHOLDERS:
-- swap in the real art with the same file names (idle, turn, aim).
local actor, super = Class(Actor, "pete")

function actor:init()
    super.init(self)

    self.name = "Pete n VB"

    self.width = 40
    self.height = 56
    self.hitbox = { 6, 40, 28, 16 }
    self.color = { 1, 1, 1 }

    self.path = "npcs/pete"
    self.default = "idle"

    self.voice = nil

    self.animations = {
        ["idle"] = { "idle", 0.25, true },
    }
    self.offsets = {
        ["idle"] = { 0, 0 },
        ["turn"] = { 0, 0 },
        ["aim"] = { 0, 0 },
    }
end

return actor
