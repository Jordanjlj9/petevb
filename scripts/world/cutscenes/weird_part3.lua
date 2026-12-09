-- Weird route, part 3 (video 232.42-376.0), played:
--   void  Kris alone in the dark (map weird_void). A door forms to his right; the player walks
--         him into it (door).
--   door  through it into the wrecked hall (map weird_wrecked), which the player walks down.
--   pete  past the middle of the hall Pete speaks up; the camera goes up to the stage and from
--         there the picture is the video's (tools/vidcut.py: vid/p3c, played by WeirdVideo on a
--         scene clock), with Pete's lines as the game's boxes, each waiting for Z. No sound from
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

        -- from here the video's picture, on the scene clock
        local world = Game.world
        local scene = Object(0, 0)
        scene:setParallax(0, 0)
        scene.layer = WORLD_LAYERS["below_textbox"] or 900
        world:addChild(scene)
        local clock = WeirdClock(T_HALL)
        scene:addChild(clock)
        local vt = clock:fn()
        local video = WeirdVideo("p3c", vt)
        video.layer = 1
        scene:addChild(video)

        local events = {
            -- (296.66) the duel starts: ShadowKristal's FRIEND INSIDE ME (Last Rodeo Mix)
            { 296.66, function() playWeirdSong("pete") end },
            -- (304.4) and stops dead before Pete's "..."
            { 304.4, function() if world.music then world.music:fade(0, 0.25, function() world.music:stop() end) end end },
        }
        modRequire("weird.scene").run(cutscene, clock, events, PAGES, CLOSES, T1)
        cutscene:closeText()
        if world.music then world.music:stop() end
        scene:remove()

        -- (376) the real fight
        return cutscene:gotoCutscene("weird_part3", "fight")
    end,

    -- (376-717) VB, part 1; then (for now) back to the menu: the flashback comes next
    fight = function(cutscene)
        if Game.world.music then Game.world.music:stop() end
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
