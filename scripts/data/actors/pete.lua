-- Overworld Pete n VB. Sprites are from the official sheet by PootStablook/PooterStapot.
--
-- Every animation, its speed and whether it loops was taken from the intro recording by matching
-- Pete's on-screen pixels against every frame of the sheet, 30 times a second. In the video almost
-- nothing loops: Pete plays a move once and holds the last frame. The only looping one is "laugh".
-- Offsets put each frame exactly where it sits on screen in the video (1x pixels).
local actor, super = Class(Actor, "pete")

local F = 1 / 12   -- the video steps Pete's frames at about 12 per second (alternating 2 and 3 frames at 30fps)

function actor:init()
    super.init(self)

    self.name = "Pete n VB"

    self.width = 55
    self.height = 77
    self.hitbox = { 8, 60, 39, 17 }
    self.color = { 1, 1, 1 }

    self.path = "npcs/pete"
    self.default = "walk"

    -- his buzzing talk tone (see Mod:onTextSound)
    self.voice = "pete"

    self.animations = {
        -- turns his back to look at his home (frames 2-5 play once, then he holds still)
        ["back_idle"]    = { "back_idle", 1 / 15, false },
        -- looks back over his shoulder ("Can't believe that you're so...")
        ["turn"]         = { "turn", F, false },
        -- spins round and draws his revolver (cut to the ambush happens on the last frame)
        ["draw"]         = { "draw", F, false },
        -- raises the gun from the crouch and keeps it pointed (sheet frames 79, 80, then 258 held)
        ["aim"]          = { "draw", F, false, frames = { 4, 5, 6 } },
        -- lowers the gun back into his crouch
        ["holster"]      = { "holster", F, false },
        -- crouched, completely still (this is how he stands for most of the talking)
        ["crouch"]       = { "crouch_still", 1, false },
        -- open-mouthed cackle; the only looping animation in the intro
        ["laugh"]        = { "laugh", F, true },
        ["talk"]         = { "talk_open", 1, false },
        -- the ending (part 4, 216-296): lying where he fell, getting up, standing hunched,
        -- a finger up ("Wait..."), a hand over his face ("I'm sorry...")
        ["prone"]        = { "prone", 1, false, frames = { 1 } },
        -- (full video 774.96) the end of his fall, after the cut from the battle: still dropping
        -- (6 px low), a bounce, settling, then flat (24 fps, like the video)
        ["prone_drop"]   = { "prone_drop", 1 / 24, false, next = "prone_land" },
        ["prone_land"]   = { "prone", 1 / 24, false, frames = { 3, 4, 4, 1 } },
        -- (796.9) he pushes himself up: one frame, then the rise
        ["prone_up"]     = { "prone", 1 / 8, false, frames = { 2 }, next = "rise" },
        ["rise"]         = { "rise", 1 / 8, false },
        ["sad"]          = { "sad", 1 / 10, false },
        ["wait"]         = { "wait", 1 / 10, false },
        ["sorry"]        = { "sorry", 1 / 10, false },
    }

    self.offsets = {
        ["walk/down"]    = { 0, 0 },
        ["walk/up"]      = { 0, 0 },
        ["walk/left"]    = { 6, 0 },
        ["walk/right"]   = { 2, 0 },
        ["back_idle"]    = { 1, -2 },
        ["turn"]         = { 6, -2 },
        ["draw"]         = { -55, -10 },
        ["holster"]      = { -55, -10 },
        ["aim_hold"]     = { -42, 1 },
        ["crouch_still"] = { -8, 6 },
        ["laugh"]        = { -2, 2 },
        ["talk_open"]    = { -6, 6 },
        ["prone"]        = { -15, 6 },
        ["prone_drop"]   = { -15, 12 },
        ["rise"]         = { -22, 6 },
        ["sad"]          = { -22, 6 },
        ["wait"]         = { -22, 6 },
        ["sorry"]        = { -22, 6 },
    }
end

return actor
