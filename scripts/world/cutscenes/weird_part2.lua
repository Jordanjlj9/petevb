-- Weird route, part 2 (video 103.6-232.4): straight after Help — Kris's silhouette begging, "Toriel
-- Used Flare", the stage on fire (Toriel: "Screw your story!"), Tenna panicking backstage, and Toriel
-- and Kris alone in the dark. Everyone on screen is played back from frames cut from the video
-- (tools/flipcut.py -> flip/*.lua) on a scene clock (WeirdClock) that follows the video's times, but
-- every box waits for Z, with the normal voices (weird/scene.lua). No sound from the video.
-- Afterwards Kris is left alone in the dark, and the player walks him to the door (weird_void).
local T0 = 103.6
local T1 = 232.42

-- { time, text, actor, face, top / auto (cut off or static) / static (TV static first) }
local PAGES = {
    { 121.333, "* I didn't see any of this in the\nscript?!", "toriel_w" },
    { 123.792, "* KSSSHH", "tenna", "static", top = true, auto = true, static = true },
    { 124.083, "* Just improvise!\n* The story is almost complete!", "tenna", "eyes", top = true },
    { 127.250, "* Screw your story!\n* I'm out of here!", "toriel_w" },
    { 131.625, "* K", "tenna", "static", auto = true, static = true },
    { 131.917, "* W-wait, WAIT!\n* You're still on fire!", "tenna", "yell" },
    { 136.958, "* K", "tenna", "static", auto = true, static = true },
    { 137.208, "* No!\n* NO!!\n* NOOOOO!!!", "tenna", "yell" },
    { 139.625, "* What have you done to my\nprecious stage?!", "tenna", "yell" },
    { 143.125, "* K", "tenna", "static", auto = true, static = true },
    { 143.375, "* You there!!\n* Grab the fire extinguishers!", "tenna", "frown" },
    { 145.958, "* Grab buckets, bottles-", "tenna", "frown", auto = true },
    { 148.083, "* GRAB A GLASS OF WATER, JUST\nANYTHING TO SAVE MY BABY!!", "tenna", "yell" },
    { 152.958, "* K", "tenna", "static", auto = true, static = true },
    { 153.208, "* Hey wait!\n* Come back!!", "tenna", "yell" },
    { 155.292, "* KSSSH", "tenna", "static", auto = true, static = true },
    { 155.542, "* Great, JUUUUUST GREAT.\n* Who would've thought that\na mimic would be flammable.", "tenna", "angry" },
    { 160.208, "* Brook T. is going to kill me\nfor letting this happen to", "tenna", "angry", auto = true },
    { 166.708, "* ...", "toriel_w", "hood" },
    { 168.292, "* I'm sorry, Kris.", "toriel_w", "hood" },
    { 170.792, "* I didn't expect things to\nend up like this.", "toriel_w", "hood" },
    { 173.750, "* I couldn't help myself after\nhearing your scream for help.", "toriel_w", "hood" },
    { 177.750, "* I thought that the actor guy\nwere about to badly hurt you.", "toriel_w", "hood" },
    { 181.417, "* Just like every other actor\nwe've...", "toriel_w", "hood" },
    { 183.625, "* Seen...", "toriel_w", "hood" },
    { 187.500, "* Kris, I want you to know that\nI've been trying to hold back\non this strange...", "toriel_w", "hood" },
    { 191.583, "* \"[color:red]Fire magic[color:reset]\".", "toriel_w", "hood" },
    { 193.792, "* I told myself to not use it\nrecklessly.\n* But only for emergencies.", "toriel_w", "hood" },
    { 202.875, "* Although.\n* I now see that I've gone too\nfar with it...", "toriel_w", "plain" },
    { 208.958, "* I think I'll move along now...\n* I need a moment to process\nall this...", "toriel_w", "plain" },
    { 213.250, "* Alone.", "toriel_w", "plain" },
    { 215.000, "* I'll be okay.\n* Please just stay safe, Kris.\n* I'll be near if you need me.", "toriel_w", "plain" },
    { 229.167, "* I just hope that Mr. VCR\nis alright.", "toriel_w", "plain" },
}
-- (where the video had no box: the scene waits there for Z too)
local CLOSES = { 123.750, 130.458, 134.625, 142.458, 152.083, 155.250, 162.417, 185.875, 198.417,
    207.292, 220.667 }

local function layer(parent, obj, z)
    obj.layer = z
    parent:addChild(obj)
    return obj
end

return {
    ---@param cutscene WorldCutscene
    start = function(cutscene)
        local world = Game.world
        Game.temp_followers = {}
        local scene = Object(0, 0)
        scene:setParallax(0, 0)
        scene.layer = WORLD_LAYERS["below_textbox"] or 900
        world:addChild(scene)
        local black = layer(scene, Rectangle(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT), 0)
        black:setColor(0, 0, 0)
        if world.music then world.music:stop() end

        local clock = WeirdClock(T0)
        scene:addChild(clock)
        local vt = clock:fn()
        local function flip(name, z, start)
            return layer(scene, WeirdFlip(name), z):sync(vt, start or vt())
        end

        local events = {}
        local function at(t, fn) table.insert(events, { t, fn }) end

        -- 103.6-119.05 on black: Kris's silhouette, "Kris begged for help", "Toriel Used Flare"
        local fl
        at(103.6, function() fl = flip("fl_black", 5) end)

        -- 119.04 a white flash; under it, the stage (still frame until 120.7)
        local white = layer(scene, Rectangle(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT), 50)
        white:setColor(1, 1, 1)
        white.alpha = 0
        local stage, group, mimi
        at(119.04, function() Game.world.timer:tween(0.21, white, { alpha = 1 }) end)
        at(119.25, function()
            if fl then fl:remove() end
            stage = layer(scene, Sprite("weird/hall/stage", 0, 0), 1)
            stage:setScale(2)
            group = flip("stage_group", 5, 120.70)
            mimi = flip("stage_mimi1", 6, 120.70)
        end)
        at(120.33, function() Game.world.timer:tween(0.34, white, { alpha = 0 }) end)
        at(127.25, function()
            mimi:remove()
            mimi = flip("stage_mimi2", 6)
        end)
        -- 131.625 cut to black
        at(131.625, function() stage:remove(); group:remove(); mimi:remove() end)

        -- 136.2 backstage, coming up out of the dark through a grey veil
        local back, tenna, gang, duck
        local veil = layer(scene, Rectangle(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT), 40)
        veil:setColor(0, 0, 0)
        veil.alpha = 0
        at(136.21, function()
            playWeirdSong("backstage")
            back = layer(scene, Sprite("weird/hall/backstage", 0, 0), 1)
            back:setScale(2)
            tenna = flip("tenna_bs", 5, 136.90)
            gang = flip("group_bs", 5, 136.90)
            veil.alpha = 1
            Game.world.timer:during(0.69, function()
                local k = math.min(1, (vt() - 136.21) / 0.69)
                -- black -> pale grey half way -> clear
                local g = math.min(1, k * 1.6) * 0.55
                veil:setColor(g, g, g)
                veil.alpha = 1 - k * 0.55 - math.max(0, k - 0.7) / 0.3 * 0.45
            end, function() veil.alpha = 0 end)
        end)
        at(143.0, function() duck = flip("duck_bs", 6) end)
        at(149.0, function() if duck then duck:remove() end end)
        at(162.417, function()
            back:remove(); tenna:remove(); gang:remove()
            if world.music then world.music:stop() end
        end)

        -- 187.4-232.4 Toriel and Kris in the dark
        -- Played with sprites, not video frames: Kris's own back sprite and Toriel's poses, put
        -- where the video has them (native px) and switched at the video's times on the scene
        -- clock, so it all waits with the text. Then she walks off to the right.
        local POSES = {
            { 187.4, "toriel_back_hood", 146, 88 },
            { 191.5, "toriel_side_hood", 151, 88 },
            { 194.0, "toriel_back_hood", 146, 88 },
            { 199.5, "toriel_back", 146, 88 },
            { 200.5, "toriel_side", 152, 88 },
            { 202.0, "toriel_front", 146, 87 },
            { 209.0, "toriel_side", 152, 88 },
            { 213.5, "toriel_front", 146, 87 },
            { 221.0, "hug", 146, 112, hug = true },
            { 223.5, "toriel_front", 146, 104 },
            { 225.0, "toriel_side", 152, 104 },
            { 225.5, "walk", 152, 103, walk = true },
        }
        at(187.4, function()
            playWeirdSong("toriel")
            local stage = layer(scene, Object(0, 0), 5)
            stage:setScale(2)
            local toriel = Sprite("weird/talk/toriel_back_hood", 146, 88)
            local kris = Sprite("party/kris/dark/walk/up_1", 150, 125)
            stage:addChild(toriel); stage:addChild(kris)
            toriel.layer, kris.layer = 1, 2
            local shown
            stage.update = function(self)
                Object.update(self)
                local t = vt()
                self.alpha = math.min(1, (t - 187.4) / 0.5)
                local pose = POSES[1]
                for _, p in ipairs(POSES) do if t >= p[1] then pose = p end end
                kris.visible = not pose.hug
                if pose.walk then
                    local d = t - pose[1]
                    toriel:setSprite("weird/talk/toriel_walk_" .. (math.floor(d * 7) % 4 + 1))
                    toriel:setPosition(pose[3] + d * 42, pose[4])
                    toriel.layer = 3
                    toriel.visible = toriel.x < 330
                elseif shown ~= pose then
                    toriel:setSprite("weird/talk/" .. pose[2])
                    toriel:setPosition(pose[3], pose[4])
                end
                shown = pose
            end
        end)

        modRequire("weird.scene").run(cutscene, clock, events, PAGES, CLOSES, T1)
        cutscene:closeText()

        -- (232.4) Kris alone in the dark: from here on it's the player's walk to the door
        cutscene:loadMap("weird_void", "spawn", "down")
        return cutscene:gotoCutscene("weird_part3", "void")
    end,
}
