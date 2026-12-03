-- Weird route, part 2 (video 103.6-232.4): straight after Help — Kris's silhouette begging, "Toriel
-- Used Flare", the stage on fire (Toriel: "Screw your story!"), Tenna panicking backstage, and Toriel
-- and Kris alone in the dark. It runs on the video's clock: the sound is the video's own recording
-- of the whole stretch (voices and music), every page of text comes up when it does in the video and
-- types out over the same time, and everyone on screen is played back from frames cut from the video
-- (tools/flipcut.py -> flip/*.lua). Z doesn't advance anything here; it's a scene to watch.
local T0 = 103.6

-- { start, typed by, text, actor, face, top } (times from the video; text exactly as it shows)
local PAGES = {
    { 121.333, 122.667, "* I didn't see any of this in the\nscript?!" },
    { 123.792, 124.042, "* KSSSHH", "tenna", "static", true },
    { 124.083, 126.000, "* Just improvise!\n* The story is almost complete!", "tenna", "eyes", true },
    { 127.250, 129.042, "* Screw your story!\n* I'm out of here!" },
    { 131.625, 131.875, "* K", "tenna", "static" },
    { 131.917, 133.583, "* W-wait, WAIT!\n* You're still on fire!", "tenna", "yell" },
    { 136.958, 137.167, "* K", "tenna", "static" },
    { 137.208, 138.542, "* No!\n* NO!!\n* NOOOOO!!!", "tenna", "yell" },
    { 139.625, 141.042, "* What have you done to my\nprecious stage?!", "tenna", "yell" },
    { 143.125, 143.333, "* K", "tenna", "static" },
    { 143.375, 145.125, "* You there!!\n* Grab the fire extinguishers!", "tenna", "frown" },
    { 145.958, 147.125, "* Grab buckets, bottles-", "tenna", "frown" },
    { 148.083, 150.667, "* GRAB A GLASS OF WATER, JUST\nANYTHING TO SAVE MY BABY!!", "tenna", "yell" },
    { 152.958, 153.167, "* K", "tenna", "static" },
    { 153.208, 155.042, "* Hey wait!\n* Come back!!", "tenna", "yell" },
    { 155.292, 155.500, "* KSSSH", "tenna", "static" },
    { 155.542, 158.833, "* Great, JUUUUUST GREAT.\n* Who would've thought that\na mimic would be flammable.", "tenna", "angry" },
    { 160.208, 162.333, "* Brook T. is going to kill me\nfor letting this happen to", "tenna", "angry" },
    { 166.708, 166.833, "* ...", "toriel_w", "hood" },
    { 168.292, 169.042, "* I'm sorry, Kris.", "toriel_w", "hood" },
    { 170.792, 172.167, "* I didn't expect things to\nend up like this.", "toriel_w", "hood" },
    { 173.750, 175.708, "* I couldn't help myself after\nhearing your scream for help.", "toriel_w", "hood" },
    { 177.750, 180.708, "* I thought that the actor guy\nwere about to badly hurt you.", "toriel_w", "hood" },
    { 181.417, 182.542, "* Just like every other actor\nwe've...", "toriel_w", "hood" },
    { 183.625, 183.875, "* Seen...", "toriel_w", "hood" },
    { 187.500, 190.292, "* Kris, I want you to know that\nI've been trying to hold back\non this strange...", "toriel_w", "hood" },
    { 191.583, 192.042, "* \"[color:red]Fire magic[color:reset]\".", "toriel_w", "hood" },
    { 193.792, 196.917, "* I told myself to not use it\nrecklessly.\n* But only for emergencies.", "toriel_w", "hood" },
    { 202.875, 205.042, "* Although.\n* I now see that I've gone too\nfar with it...", "toriel_w", "plain" },
    { 208.958, 212.000, "* I think I'll move along now...\n* I need a moment to process\nall this...", "toriel_w", "plain" },
    { 213.250, 213.458, "* Alone.", "toriel_w", "plain" },
    { 215.000, 219.167, "* I'll be okay.\n* Please just stay safe, Kris.\n* I'll be near if you need me.", "toriel_w", "plain" },
    { 229.167, 230.292, "* I just hope that Mr. VCR\nis alright.", "toriel_w", "plain" },
}
-- when a box goes away with nothing after it
local CLOSES = { 123.750, 130.458, 134.625, 142.458, 152.083, 155.250, 162.417, 185.875, 198.417,
    207.292, 220.667, 232.375 }

local function visibleLength(text)
    return #(text:gsub("%[[^%]]*%]", ""))
end

local function layer(parent, obj, z)
    obj.layer = z
    parent:addChild(obj)
    return obj
end

return {
    ---@param cutscene WorldCutscene
    start = function(cutscene)
        local world = Game.world
        local scene = Object(0, 0)
        scene:setParallax(0, 0)
        scene.layer = WORLD_LAYERS["below_textbox"] or 900
        world:addChild(scene)
        local black = layer(scene, Rectangle(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT), 0)
        black:setColor(0, 0, 0)

        -- the clock: the recording's own position (it starts at video time T0)
        local music = world.music
        music:play("weird_scene2", 1, 1)
        music:setLooping(false)
        local started = love.timer.getTime()
        local function vt()
            local p = music.source and music:isPlaying() and music:tell() or nil
            if p and p > 0 then return T0 + p end
            return T0 + (love.timer.getTime() - started)
        end

        local events = {}
        local function at(t, fn) table.insert(events, { t, fn, #events }) end

        -- 103.6-119.05 on black: Kris's silhouette, "Kris begged for help", "Toriel Used Flare"
        local fl
        at(103.6, function() fl = layer(scene, WeirdFlip("fl_black"), 5) end)

        -- 119.04 a white flash; under it, the stage (still frame until 120.7)
        local white = layer(scene, Rectangle(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT), 50)
        white:setColor(1, 1, 1)
        white.alpha = 0
        local stage, group, mimi
        at(119.04, function()
            Game.world.timer:tween(0.21, white, { alpha = 1 })
        end)
        at(119.25, function()
            if fl then fl:remove() end
            stage = layer(scene, Sprite("weird/hall/stage", 0, 0), 1)
            stage:setScale(2)
            group = layer(scene, WeirdFlip("stage_group"), 5)
            mimi = layer(scene, WeirdFlip("stage_mimi1"), 6)
            group.playing, mimi.playing = false, false
            group:update(); mimi:update()
        end)
        at(120.33, function() Game.world.timer:tween(0.34, white, { alpha = 0 }) end)
        at(120.70, function() group.playing, mimi.playing = true, true end)
        at(127.25, function()
            mimi:remove()
            mimi = layer(scene, WeirdFlip("stage_mimi2"), 6)
        end)
        -- 131.625 cut to black
        at(131.625, function() stage:remove(); group:remove(); mimi:remove() end)

        -- 136.2 backstage, coming up out of the dark through a grey veil
        local back, tenna, gang, duck
        local veil = layer(scene, Rectangle(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT), 40)
        veil:setColor(0, 0, 0)
        veil.alpha = 0
        at(136.21, function()
            back = layer(scene, Sprite("weird/hall/backstage", 0, 0), 1)
            back:setScale(2)
            tenna = layer(scene, WeirdFlip("tenna_bs"), 5)
            gang = layer(scene, WeirdFlip("group_bs"), 5)
            tenna.playing, gang.playing = false, false
            tenna:update(); gang:update()
            veil.alpha = 1
            Game.world.timer:during(0.69, function()
                local k = math.min(1, (vt() - 136.21) / 0.69)
                -- black -> pale grey half way -> clear
                local g = math.min(1, k * 1.6) * 0.55
                veil:setColor(g, g, g)
                veil.alpha = 1 - k * 0.55 - math.max(0, k - 0.7) / 0.3 * 0.45
            end, function() veil.alpha = 0 end)
        end)
        at(136.90, function() tenna.playing, gang.playing = true, true end)
        at(143.0, function() duck = layer(scene, WeirdFlip("duck_bs"), 6) end)
        at(149.0, function() if duck then duck:remove() end end)
        at(162.417, function() back:remove(); tenna:remove(); gang:remove() end)

        -- 187.4-232.4 Toriel and Kris in the dark
        local talk
        at(187.4, function() talk = layer(scene, WeirdFlip("talk_black"), 5) end)

        -- the text
        for _, p in ipairs(PAGES) do
            at(p[1], function()
                local n = visibleLength(p[3])
                local speed = n / math.max(0.05, (p[2] - p[1])) / 30
                local text = string.format("[voice:silent][speed:%.3f]", speed) .. p[3]
                cutscene:text(text, p[5], p[4], { top = p[6] == true, wait = false, advance = false, skip = false, talk = false })
            end)
        end
        for _, t in ipairs(CLOSES) do at(t, function() cutscene:closeText() end) end

        table.sort(events, function(a, b) if a[1] == b[1] then return a[3] < b[3] end return a[1] < b[1] end)
        for _, e in ipairs(events) do
            cutscene:wait(function() return vt() >= e[1] end)
            e[2]()
        end
        cutscene:wait(function() return vt() >= 232.42 end)
        music:stop()
        cutscene:closeText()
        if talk then talk:remove() end
        scene:remove()

        cutscene:wait(0.5)
        local card = WeirdCard("WEIRD ROUTE", "The rest of the route (Pete, and the battle with\nVB) is still being built.\n\nBack to the title menu...")
        Game.world:addChild(card)
        cutscene:wait(function() return card.done end)
        card:remove()
        return cutscene:gotoCutscene("pete_menu", "start")
    end,
}
