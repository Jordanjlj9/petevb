-- Weird route, part 1 (video "Friends Till The End" 9.4-47.7), played: you walk Kris down
-- Tenna's hall (map weird_hall) with Toriel behind; half way down Tenna calls out and the camera
-- goes over to him for his pitch; then you climb the stairs onto the stage yourself, where
-- Mimiquin is called in and it's showtime (the battle). Every box waits for Z. Positions are the
-- video's (native px on the hall backdrop, doubled for the world).
local function static(cutscene, text)
    Assets.playSound("weird/static")
    cutscene:text(text .. "[wait:4]", "static", "tenna", { top = true, auto = true })
end

local function tenna(cutscene, text, face)
    cutscene:text(text, face, "tenna", { top = true })
end

local function overlay(color, alpha)
    local r = Rectangle(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
    r:setParallax(0, 0)
    r:setColor(color[1], color[2], color[3])
    r.alpha = alpha
    r.layer = WORLD_LAYERS["below_textbox"] or 900
    Game.world:addChild(r)
    return r
end

return {
    ---@param cutscene WorldCutscene
    start = function(cutscene)
        -- Kris alone in the party, Toriel walking behind (put back when the route ends)
        WEIRD_SAVED = WEIRD_SAVED or { party = Game.party, temp = Game.temp_followers }
        Game.party = { Game:getPartyMember("kris") }
        Game.temp_followers = { "toriel_hood" }
        local kchar = Game:getPartyMember("kris")
        kchar:setHealth(kchar:getStat("health"))
        Game:setFlag("weird_greeted", false)
        if Game.world.music then Game.world.music:stop() end

        cutscene:loadMap("weird_hall", "spawn", "right")
        local black = overlay({ 0, 0, 0 }, 1)
        playWeirdSong("hall")
        -- (9.4) up out of the dark, and a few steps in
        cutscene:wait(0.3)
        Game.world.timer:tween(0.35, black, { alpha = 0 }, "linear", function() black:remove() end)
        local kris = cutscene:getCharacter("kris")
        local toriel = cutscene:getCharacter("toriel_hood")
        if toriel then toriel:setFacing("right") end
        cutscene:wait(cutscene:walkTo(kris, 120 * 2, 352 * 2, 1.1, "right"))
        if toriel then toriel:setFacing("right") end
    end,

    -- (15.6) half way down the hall: Tenna, still off to the right
    greet = function(cutscene)
        if Game:getFlag("weird_greeted", false) then return end
        Game:setFlag("weird_greeted", true)
        local kris = cutscene:getCharacter("kris")
        kris:setFacing("right")
        -- (both turn to the voice)
        local toriel = cutscene:getCharacter("toriel_hood")
        if toriel then toriel:setFacing("right") end
        static(cutscene, "* KSSSHH-")
        tenna(cutscene, "* Why if it isn't my two\nshining stars!", "smile")
        -- (18.5-20.5) the camera goes over to him
        cutscene:detachCamera()
        cutscene:wait(cutscene:panTo((544 + 160) * 2, (190 + 120) * 2, 2.0))
        static(cutscene, "* KSS")
        tenna(cutscene, "* You're just in time for your\nsecond take on the:\n\"Fight Against A Dopple\" role.", "smile")
        tenna(cutscene, "* And don't you worry, Kris!", "eyes")
        tenna(cutscene, "* Your mom will play as your\nsidekick since your \"friend\"\ncouldn't attend in time.", "smile")
        tenna(cutscene, "* So get your caboose up on\nstage and let's get this\nstory going!", "smile")
        cutscene:wait(cutscene:attachCamera(1.0))
    end,

    -- talking to him again
    tenna = function(cutscene)
        if not Game:getFlag("weird_greeted", false) then return end
        tenna(cutscene, "* So get your caboose up on\nstage and let's get this\nstory going!", "smile")
    end,

    -- (37.4) on the stage: Mimiquin's call, and showtime
    stage = function(cutscene)
        local kris = cutscene:getCharacter("kris")
        local toriel = cutscene:getCharacter("toriel_hood")
        cutscene:detachFollowers()
        -- the stage lights (the lit stage frame from the video over the dim one)
        local lit = Sprite("weird/hall/stage", 545 * 2, 9 * 2)
        lit:setScale(2)
        lit.alpha = 0
        lit.layer = (Game.world.map.image_layers["background"] and Game.world.map.image_layers["background"].layer or 0) + 0.01
        Game.world:addChild(lit)
        Game.world.timer:tween(0.5, lit, { alpha = 1 })
        kris.weird_lit = true
        if toriel then toriel.weird_lit = true end
        cutscene:detachCamera()
        cutscene:panTo((545 + 160) * 2, (9 + 120) * 2, 1.0)
        -- (their marks: Kris centre 638 / feet 158, Toriel 613 / 183)
        cutscene:walkTo(kris, 638 * 2, 158 * 2, 0.9, "right")
        if toriel then cutscene:walkTo(toriel, 613 * 2, 183 * 2, 1.1, "right") end
        cutscene:wait(1.2)

        -- (39.6) Mimiquin's call
        static(cutscene, "* KSSSHH")
        tenna(cutscene, "* MIMIQUIN!!\n* You're up!", "yell")
        -- (42.0-42.7) it slides in from the right
        local mimi = Sprite("weird/hall/mimiquin", 865 * 2, (173 - 69) * 2)
        mimi:setScale(2)
        mimi.layer = kris.layer
        Game.world:addChild(mimi)
        Game.world.timer:tween(0.72, mimi, { x = 745 * 2 }, "out-quad")
        cutscene:wait(1.0)
        static(cutscene, "* KSS")
        tenna(cutscene, "* Now let's get this right this\ntime!", "smile")
        -- (45.6) showtime: the stage washes out white
        local white = overlay({ 1, 1, 1 }, 0)
        cutscene:text("* IT'S SHOWTIME!![wait:10]", "smile", "tenna", { top = true, auto = true, wait = false })
        Game.world.timer:tween(0.8, white, { alpha = 1 })
        cutscene:wait(1.6)
        cutscene:wait(function() return not cutscene.textbox or cutscene.textbox.parent == nil end)
        cutscene:closeText()
        if Game.world.music then Game.world.music:stop() end

        -- (47.9) the battle: Kris alone (Toriel stands to the side)
        cutscene:startEncounter("weird_mimiquin", false)
        local kchar = Game:getPartyMember("kris")
        kchar:setHealth(kchar:getStat("health"))
        white:remove()
        mimi:remove()
        -- (103.6) Help cuts straight to black: what's left of the stage is part 2
        return cutscene:gotoCutscene("weird_part2", "start")
    end,
}
