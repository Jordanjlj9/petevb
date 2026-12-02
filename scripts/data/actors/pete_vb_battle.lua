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
    -- his buzzing talk tone (see Mod:onTextSound)
    self.voice = "pete"

    self.path = "enemies/pete_vb"
    self.default = "idle"

    self.animations = {
        ["idle"]       = { "idle", F, true },
        ["talk"]       = { "talk_open", 1, false },
        ["aim"]        = { "aim_hold", 1, false },
        ["stare"]      = { "stare", F, false },
        -- turns round to look straight out at us ("Are y'all seeing what I'm seeing?", r4 0-1.5)
        ["look_out"]   = { "talk_b", 1 / 15, false },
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
        -- turn 10 (part 4, 103.3-106): he straightens up, twirls the lasso and stands tall
        ["standup"]    = { "standup", 1 / 14, false },
        -- the lasso throw (part 4, 108.8-109.5 and 177.7)
        ["lasso"]      = { "lasso", 1 / 14, false },
        -- the lead-in to the Grand Finale (part 4, 103.4-109.35, sheet cells 287-331, frame-matched at
        -- 15 fps): he stands up and stomps around in a rage, turns his back and fumes (steam out of
        -- his head), crouches back down and holds still while he talks; then winds up the lasso
        ["rage"]       = { "rage", 1 / 12.5, false },
        ["rage_hold"]  = { "rage", 1, false, frames = { 35 } },
        ["windup"]     = { "windup", 1 / 15, false },
        -- the Grand Finale's lasso (part 4, 109.4-111.5, sheet cells 332-347): the throw, then (dark)
        -- he spins into a tornado yanking the SOUL round, and holds the lasso up over his head
        ["flasso_throw"]  = { "flasso", 1 / 15, false, frames = { 1, 2, 3, 4, 5, 6 } },
        ["dark_flasso_spin"] = { "dark_flasso", 1 / 15, false, frames = { 7, 8, 9, 10, 11, 12 } },
        ["dark_flasso_hold"] = { "dark_flasso", 1 / 15, false, frames = { 13, 14, 15, 16 } },
        ["dark_aim"]   = { "dark_aimd", 1, false, frames = { 1 } },
        ["dark_crouch"] = { "dark_crouchgun", 1, false, frames = { 1 } },
        -- part 4, 199-216: the little BANG! flag, then he drops it and falls over
        ["dark_bang"]  = { "dark_bang", 1, false, frames = { 1 } },
        ["dark_shootup"] = { "dark_shoot", 1 / 15, false, frames = { 4, 5, 6, 7, 8, 9 } },
        ["dark_drop"]  = { "dark_fall", 1 / 10, false, frames = { 1, 2, 3 } },
        ["dark_fall"]  = { "dark_fall", 1 / 10, false },
        -- his last stand (part 4, 191.5-216, sheet cells 348-393 = dark_end_1..46, frame-matched):
        -- aims, fires (191.9) and the recoil throws his arm up; a little BANG! flag pops out of the
        -- barrel (199.0); he lowers it (201.2), sulks (207.2), lets it drop (213.7) and falls flat
        ["dark_end_aim"]   = { "dark_end", 1, false, frames = { 2 } },
        ["dark_end_shoot"] = { "dark_end", 1 / 10, false, frames = { 3, 4, 5, 6, 9 } },
        ["dark_end_flag"]  = { "dark_end", 1 / 10, false, frames = { 10, 11, 12, 13, 14, 13, 14, 13, 14, 15, 16, 17 } },
        ["dark_end_lower"] = { "dark_end", 1 / 10, false, frames = { 18, 19, 20, 21, 22, 23, 24, 24, 24, 25, 26, 26, 26, 26, 26, 26, 26, 27, 28, 29, 30, 31 } },
        ["dark_end_sigh"]  = { "dark_end", 1 / 10, false, frames = { 32, 33, 34, 35 } },
        ["dark_end_drop"]  = { "dark_end", 1 / 10, false, frames = { 36, 37, 38, 39, 40, 41, 42 } },
        ["dark_end_fall"]  = { "dark_end", 1 / 10, false, frames = { 43, 44, 45, 46 } },
        -- (215.67) the moment he tips over, which the battle then turns into the fall itself
        ["dark_end_tip"]   = { "dark_end", 1, false, frames = { 43 } },
        -- quick draw (part 3, 175-195): ready stance, then the draw into the aim
        -- (waiting for DRAW!: hand hovering at his hip, gun still holstered; reconstructed from
        -- the recording, r3 177.9-178.35, as there's no such frame on the sheet)
        ["dark_ready"] = { "dark_wait", 1, false, frames = { 1 } },
        ["dark_draw"]  = { "dark_draw", 1 / 20, false, frames = { 4, 5, 6 } },
        -- "A friend for a friend" (part 3, 15.6-35.1): hugs VB, throws the head out on its tether,
        -- turns round and stands holding it (sheet cells 264-286); turns back at the end
        ["dark_vbout"]  = { "dark_vb", 1 / 14, false, frames = { 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22 } },
        ["dark_vbhold"] = { "dark_vb", 1, false, frames = { 22 } },
        -- "Tighten your boots" (part 4, 20.0-33.7): stands up and tap dances (cells 203-232)
        --   1-3 stands up, 4-21 the toe-tapping loop, 22-24 lunges with his leg out to the right (every
        --   stomp), 25-28 back up, 29-30 the kick with his leg out to the left
        ["dark_tapstart"] = { "dark_tap", 1 / 10, false, frames = { 2, 3, 4 }, next = "dark_tap" },
        ["dark_tap"]      = { "dark_tap", 1 / 10, true, frames = { 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21 } },
        ["dark_tapup"]    = { "dark_tap", 1 / 10, false, frames = { 1, 2, 3, 4 }, next = "dark_tap" },
        ["dark_taplunge"] = { "dark_tap", 1 / 20, false, frames = { 22, 23, 24 } },
        ["dark_tapback"]  = { "dark_tap", 1 / 10, false, frames = { 25, 26, 27, 28 }, next = "dark_tap" },
        ["dark_tapkick"]  = { "dark_tap", 1 / 20, false, frames = { 29, 30 } },
        ["dark_tapdown"]  = { "dark_tap", 1 / 10, false, frames = { 3, 2, 1 } },
        ["dark_vbpull"] = { "dark_vb", 1, false, frames = { 21 } },
        ["dark_vbin"]   = { "dark_vb", 1 / 10, false, frames = { 15, 14, 13 }, next = "dark" },
        -- the end of YEE-HAW! (part 3, 34.27-35.07, sheet cells 182-184 and 202): when the head
        -- snaps back in he's yanked over to the right, staggers, then stomps back to his spot
        ["dark_recoil"]     = { "dark_recoil", 1, false, frames = { 2 } },
        -- the boot swing (turn 2, part 2 69.27; sheet cells 236-239): ONE swing, frame-matched at
        -- 30 fps (5, 2, 3 frames), then he holds the last pose until he crouches again (77.9)
        ["dark_swing"]      = { "dark_swing", 1 / 30, false, frames = { 1, 1, 1, 1, 1, 2, 2, 3, 3, 3, 4 } },
        ["dark_recoilwalk"] = { "dark_recoil", 1 / 15, true, frames = { 3, 4, 1 } },
        -- before the horse comes (part 3, 70.38-71.32; sheet cells 182-190, frame-matched at 30 fps):
        -- he turns, crouches and whistles for it twice, and straightens up again
        ["dark_whistle"] = { "dark_whistle", 1 / 30, false, frames = {
            1, 1, 1, 2, 2, 3, 3, 3, 3, 3, 4, 4, 4, 5, 5, 4, 4, 4, 5, 5, 6, 6, 6, 7, 7, 8, 8, 8, 9 },
            next = "dark" },
        -- (71.65) and leaps up onto it as it comes in
        ["dark_leap"] = { "dark_whistle", 1 / 30, false, frames = { 2, 3 } },
        ["dark_gunup"] = { "dark_shoot", 1 / 12, false, frames = { 7, 8, 9 } },
        -- "Lock and loaded" (part 2, 29.2-29.6): aims, BLAM!!! (muzzle flash), recoil
        ["dark_aimshot"] = { "dark_shoot", 1, false, frames = { 2 } },
        ["dark_blam"]    = { "dark_shoot", 1 / 30, false, frames = { 4, 5, 6 } },
    }
    self.offsets = {
        ["talk_open"]  = { 2, 0 },
        ["aim_hold"]   = { -30, -5 },
        ["stare"]      = { 2, -4 },
        ["talk_b"]     = { 2, -4 },
        ["unstare"]    = { 2, -4 },
        ["gunload"]    = { -19, 1 },
        ["unload"]     = { -19, 1 },
        ["shoot"]      = { -45, -16 },
        ["dark_shoot"] = { -45, -16 },
        ["hurt"]       = { 6, -4 },
        ["spared"]     = { 2, -4 },
        ["standup"]    = { -21, -26 },
        ["lasso"]      = { -23, -5 },
        ["rage"]       = { -11, -25 },
        ["windup"]     = { -26, -27 },
        ["flasso"]     = { -26, -27 },
        ["dark_flasso"] = { -26, -27 },
        ["dark_aimd"]  = { -29, -5 },
        ["dark_crouchgun"] = { -14, 1 },
        ["dark_bang"]  = { -30, -29 },
        ["dark_fall"]  = { -47, -29 },
        ["dark_end"]   = { -43, -28 },
        ["dark_draw"]  = { -45, -16 },
        ["dark_wait"]  = { 7, -10 },
        ["dark_vb"]    = { -23, -5 },
        ["dark_tap"]   = { -9, -11 },
        ["dark_recoil"] = { -19, -7 },
        ["dark_swing"]  = { -12, -3 },
        ["dark_whistle"] = { 17, -7 },
    }
end

return actor
