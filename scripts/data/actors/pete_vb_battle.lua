-- Battle sprite for Pete n VB (official sheet by PootStablook/PooterStapot).
--
-- Matched frame by frame against the fight recordings (30 checks per second):
--   * idle crouch (frames 1-9) is the ONLY thing that loops, at ~12 frames a second
--   * everything else plays once and holds its last frame
--   * "stare" is how he watches Kris's dance, "unstare" + "gunload" is him reloading after a
--     cylinder gets emptied (the "6/6" moment), "talk" is the open-mouth frame he holds while speaking
-- Offsets line every pose up on his feet (1x pixels). "dark" poses are his normal frames with a
-- light-grey edge (exactly how he looks in the video while the screen is dark).
local actor, super = Class(Actor, "pete_vb_battle")

local F = 1 / 12

function actor:init()
    super.init(self)

    self.name = "Pete n VB"
    self.width = 61
    self.height = 70
    self.color = { 1, 1, 1 }

    self.path = "enemies/pete_vb"
    self.default = "idle"

    self.animations = {
        ["idle"]       = { "idle", F, true },
        ["talk"]       = { "talk_open", 1, false },
        ["aim"]        = { "aim_hold", 1, false },
        ["stare"]      = { "stare", F, false },
        ["unstare"]    = { "unstare", F, false, next = "gunload" },
        -- sheet frames 114-139, then back to 114 and hold (video: ~2.2s)
        ["gunload"]    = { "gunload", F, false, frames = { 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 1 } },
        ["reload"]     = { "gunload", F, false, frames = { 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 1 } },
        ["unload"]     = { "unload", F, false },
        ["shoot"]      = { "shoot", F, false },
        ["dark"]       = { "dark", F, true },
        ["dark_shoot"] = { "dark_shoot", F, false },
        ["hurt"]       = { "hurt", 1, false },
        ["spared"]     = { "spared", 1, false },
    }
    self.offsets = {
        ["talk_open"]  = { 2, 0 },
        ["aim_hold"]   = { -30, -5 },
        ["stare"]      = { 2, -4 },
        ["unstare"]    = { 2, -4 },
        ["gunload"]    = { -19, 1 },
        ["unload"]     = { -19, 1 },
        ["shoot"]      = { -45, -16 },
        ["dark_shoot"] = { -45, -16 },
        ["hurt"]       = { 6, -4 },
        ["spared"]     = { 2, -4 },
    }
end

return actor
