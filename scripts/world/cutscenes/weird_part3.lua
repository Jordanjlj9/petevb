-- Weird route, part 3 (video 232.42-376.0), played:
--   void  Kris alone in the dark (map weird_void). A door forms to his right; the player walks
--         him into it (door).
--   door  through it into the wrecked hall (map weird_wrecked), which the player walks down.
--   pete  past the middle of the hall Pete speaks up; the camera goes up to the stage and from
--         there it's played with sprites on the stage (no frames of the video), on a
--         scene clock, with Pete's lines as the game's boxes, each waiting for Z. No sound from
--         the video: Pete's voice blip and the real songs only.
local T_HALL = 267.6
local T1 = 376.0

-- { time, text, actor } (Pete; no portrait)
local PAGES = {
    { 268.420, "* I don't know if I should thank\nyou for making my job easier.\n* Or get mad for being too late." },
    { 273.670, "* But why should that matter now.\n* I no longer have any interest for\nrevenge anymore." },
    { 279.295, "* The only thing that interests me\nnow, is [color:red]YOU[color:reset]!" },
    { 285.337, "* I've been yearning for a duel till\nthe end.\n* So what do you say?" },
    { 290.950, "* Let the ashes flow from our grand\nduel!" },
    { 307.003, "* ..." },
    { 308.750, "* You know what.\n* How about we make this interesting." },
    { 312.753, "* Put your friend aside, and I will put\nmine." },
    { 316.503, "* Let's raise the stakes where the\nwinner gets it all!" },
    { 319.670, "* Not that your victory will matter\nanyways." },
    { 322.378, "* BUT MINE WILL." },
    { 328.045, "* So show me...\n* Our little game of pretend is over." },
    { 332.795, "* Show yourself already.\n* We both know your friend never\nbelonged to you." },
    { 344.230, "* That's more like it!\n* And since you're so cooperative." },
    { 348.587, "* Allow my friend introduce you..." },
    { 350.837, "* To [color:red]ME[color:reset]." },
    { 366.462, "* As the years go by our duel will echo\nthrough the burnt halls." },
    { 370.962, "* And if there's one thing for certain..." },
}
for _, p in ipairs(PAGES) do p[3] = "pete" end
-- (the last two are VB, speaking from the dark: his own voice)
for _, p in ipairs(PAGES) do if p[1] > 366 then p[3] = nil; p[2] = "[voice:vb]" .. p[2] end end
local CLOSES = { 282.920, 289.837, 294.400, 325.295, 337.750, 353.400, 370.128, 375.620 }

local function overlay(color, alpha)
    local r = Rectangle(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
    r:setParallax(0, 0)
    r:setColor(color[1], color[2], color[3])
    r.alpha = alpha
    r.layer = WORLD_LAYERS["below_textbox"] or 900
    Game.world:addChild(r)
    return r
end

--- Back to the title menu, with the party as it was before the route.
local function finish(cutscene)
    if WEIRD_SAVED then
        Game.party = WEIRD_SAVED.party
        Game.temp_followers = WEIRD_SAVED.temp or {}
        WEIRD_SAVED = nil
    end
    if Game.world.music then Game.world.music:stop() end
    cutscene:loadMap("pete_set")
    return cutscene:gotoCutscene("pete_menu", "start")
end

return {
    ---@param cutscene WorldCutscene
    void = function(cutscene)
        local kris = cutscene:getCharacter("kris")
        kris:setFacing("down")
        cutscene:wait(1.2)
        -- (236.8-238.0) the door forms on his right
        local door = Sprite("weird/talk/door", 1020, 370)
        door:setScale(2)
        door.layer = kris.layer - 0.5
        door.alpha = 0
        Game.world:addChild(door)
        WEIRD_DOOR = door
        Game.world.timer:tween(0.8, door, { alpha = 1 })
        cutscene:wait(0.6)
        kris:setFacing("right")
    end,

    -- (240.3-241.3) through the door
    door = function(cutscene)
        local kris = cutscene:getCharacter("kris")
        local door = WEIRD_DOOR
        cutscene:wait(cutscene:walkTo(kris, 1066, 484, 0.4, "right"))
        Game.world.timer:tween(0.45, kris, { alpha = 0 })
        if door then
            -- (it closes from the right, onto its left edge)
            Game.world.timer:tween(1.0, door, { scale_x = 0 }, "in-quad")
        end
        cutscene:wait(1.7)
        local black = overlay({ 0, 0, 0 }, 1)
        cutscene:wait(1.0)
        WEIRD_DOOR = nil
        cutscene:loadMap("weird_wrecked", "spawn", "right")
        -- (242.98-243.75) the wrecked hall comes up out of the dark
        black = overlay({ 0, 0, 0 }, 1)
        playWeirdSong("wrecked")
        Game.world.timer:tween(0.77, black, { alpha = 0 }, "out-quad", function() black:remove() end)
        cutscene:wait(0.8)
    end,

    -- (257.5-267.6) by the stage
    pete = function(cutscene)
        local kris = cutscene:getCharacter("kris")
        local dist = math.abs(kris.x - 700 * 2) + math.abs(kris.y - 354 * 2)
        cutscene:wait(cutscene:walkTo(kris, 700 * 2, 354 * 2, math.max(0.2, dist / 124), "right"))
        cutscene:text("* Well, well, well.\n* Look what the cat dragged in!", nil, "pete")
        -- (264.2-267.6) he looks up; the camera goes up to the stage
        kris:setFacing("up")
        cutscene:detachCamera()
        cutscene:wait(cutscene:panTo((539.5 + 160) * 2, (0.5 + 120) * 2, 3.4, "in-out-sine"))

        -- from here: the stage, played with sprites on the scene clock (no frames of the video).
        -- Everything is placed in the video's own pixels (320x240) and drawn at 2x.
        local world = Game.world
        local scene = Object(0, 0)
        scene:setParallax(0, 0)
        scene.layer = WORLD_LAYERS["below_textbox"] or 900
        world:addChild(scene)
        local function add(obj, z)
            obj.layer = z
            scene:addChild(obj)
            return obj
        end
        local function fill(r, g, b, z)
            local rect = add(Rectangle(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT), z)
            rect:setColor(r, g, b)
            return rect
        end
        -- a sprite by its feet: x = centre, y = bottom, in the video's pixels
        local function figure(path, x, y, z)
            local spr = add(Sprite(path), z)
            spr:setScale(2)
            spr:setOrigin(0.5, 1)
            spr:setPosition(x * 2, y * 2)
            return spr
        end
        local function pose(spr, path, speed, loop)
            spr:setSprite(path)
            if speed then spr:play(speed, loop) end
        end

        local stage = add(Sprite("weird/hall/stage_wrecked", 0, 0), 1)
        stage:setScale(2)
        stage.alpha = 0
        Game.world.timer:tween(0.3, stage, { alpha = 1 })
        -- (267.6) Pete leans on the amp
        local pete = figure("enemies/pete_vb/dark_wait_1", 178, 144, 5)
        pete.alpha = 0
        Game.world.timer:tween(0.3, pete, { alpha = 1 })
        local kris

        local function runPart(t0, t1, events)
            local clock = WeirdClock(t0)
            scene:addChild(clock)
            local pages, closes = {}, {}
            for _, pg in ipairs(PAGES) do if pg[1] >= t0 and pg[1] < t1 then table.insert(pages, pg) end end
            for _, c in ipairs(CLOSES) do if c >= t0 and c <= t1 then table.insert(closes, c) end end
            modRequire("weird.scene").run(cutscene, clock, events, pages, closes, t1)
            clock:remove()
        end

        -- 267.6-297: his speech, Kris comes up on stage, "Let the ashes flow..."
        local white
        runPart(T_HALL, 297.0, {
            { 273.6, function() pose(pete, "enemies/pete_vb/dark", 1 / 10, true) end },
            { 281.0, function() pose(pete, "enemies/pete_vb/dark_tap_8") end },
            -- (284.6-285.5) Kris climbs up the stairs on the left
            { 284.6, function()
                kris = figure("party/kris/dark/walk/up", 80, 192, 4)
                kris:play(0.15, true)
                kris:slideTo(82 * 2, 161 * 2, 0.9)
            end },
            { 285.2, function() pose(pete, "enemies/pete_vb/dark", 1 / 10, true) end },
            { 285.6, function() kris:setSprite("party/kris/dark/walk/right_1") end },
            -- (290.6) it all washes out white: the duel
            { 290.6, function()
                white = fill(1, 1, 1, 50)
                white.alpha = 0
                Game.world.timer:tween(0.45, white, { alpha = 1 })
            end },
            { 296.66, function() playWeirdSong("pete") end },
        })
        cutscene:closeText()

        -- (297-305.6) the duel starts for real... and Pete calls it off
        cutscene:startEncounter("weird_pete_duel", false)
        if world.music then world.music:stop() end
        white.alpha = 0
        kris:setPosition(71 * 2, 155 * 2)
        pete:setPosition(220 * 2, 149 * 2)
        pose(pete, "enemies/pete_vb/dark", 1 / 10, true)

        -- 306-376: "...", the stakes, BUT MINE WILL, the dark, VB
        local black = fill(0, 0, 0, 40)
        black.alpha = 0
        local sil = {}
        runPart(306.0, T1, {
            -- (323.6) VB starts coming out of him; (325.33) black
            { 323.6, function() pose(pete, "enemies/pete_vb/dark_vb", 1 / 14, false) end },
            { 325.33, function() black.alpha = 1 end },
            -- (337.7) white: Kris's silhouette
            { 337.7, function()
                white.alpha = 1
                white.layer = 41
                sil.kris = figure("party/kris/dark/walk/right_1", 82, 154, 42)
                sil.kris:setColor(0, 0, 0)
            end },
            -- (343.1) Kris goes down; his SOUL hangs there
            { 343.1, function()
                sil.kris:setSprite("party/kris/dark/battle/defeat_1")
                sil.kris:setPosition(52 * 2, 154 * 2)
                sil.soul = figure("player/heart", 91, 150, 42)
                sil.soul:setScale(1)
                sil.soul:setColor(0, 0, 0)
            end },
            -- (351.0) Pete's silhouette on the right; (354-359.9) his friend rises out of him
            { 351.0, function()
                sil.pete = figure("enemies/pete_vb/dark_tap_8", 246, 154, 42)
                sil.pete:setColor(0, 0, 0)
            end },
            { 354.0, function()
                sil.pete:setSprite("enemies/pete_vb/dark_vb")
                sil.pete:play(5.9 / 22, false)
            end },
            -- (360) black; VB's eyes open in the dark
            { 360.0, function()
                for _, o in pairs(sil) do o:remove() end
                white.alpha = 0
                black.layer = 45
            end },
            { 364.5, function()
                local eyes = add(Object(0, 0), 46)
                eyes.alpha = 0
                eyes.draw = function(o)
                    Draw.setColor(1, 1, 1, o.alpha)
                    love.graphics.ellipse("fill", 456, 140, 9, 11)
                    love.graphics.ellipse("fill", 478, 142, 9, 11)
                    Draw.setColor(0, 0, 0, o.alpha)
                    love.graphics.circle("fill", 459, 143, 3)
                    love.graphics.circle("fill", 481, 145, 3)
                    Draw.setColor(1, 1, 1, 1)
                end
                Game.world.timer:tween(0.6, eyes, { alpha = 1 })
            end },
            -- (373.83) ENEMY INSIDE ME
            { 373.83, function() playWeirdSong("vb") end },
        })
        cutscene:closeText()
        scene:remove()

        -- (376) the real fight
        return cutscene:gotoCutscene("weird_part3", "fight")
    end,

    -- (376-717) VB, part 1; then (for now) back to the menu: the flashback comes next
    fight = function(cutscene)
        cutscene:startEncounter("weird_vb", false)
        local kchar = Game:getPartyMember("kris")
        kchar:setHealth(kchar:getStat("health"))
        cutscene:wait(0.5)
        local card = WeirdCard("WEIRD ROUTE", "VB's flashback and the rest of the fight\nare still being built.\n\nBack to the title menu...")
        Game.world:addChild(card)
        cutscene:wait(function() return card.done end)
        card:remove()
        return finish(cutscene)
    end,
}
