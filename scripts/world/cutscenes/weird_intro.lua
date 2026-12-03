-- Weird route, part 1 (video "Friends Till The End" 9.4-47.7): Kris and Toriel walk into Tenna's
-- studio hall; Tenna (on his stand, part of the background) gives them their "second take";
-- they climb onto the stage, Mimiquin slides in, and "IT'S SHOWTIME". All the times below are the
-- video's; Tenna's voice for each line is cut from it (static and all) and starts with the box.
-- The battle after it isn't built yet: the scene ends on a card and goes back to the title menu.
local KRIS_WALK = { "party/kris/dark/walk/right_1", "party/kris/dark/walk/right_2",
    "party/kris/dark/walk/right_3", "party/kris/dark/walk/right_4" }
local TORIEL_WALK = { "weird/hall/toriel_walk_1", "weird/hall/toriel_walk_2",
    "weird/hall/toriel_walk_3", "weird/hall/toriel_walk_4" }
-- the dim hall (measured on Kris: video colour / sprite colour); Toriel's frames are cut from
-- the lit stage, so hers is relative to that
local HALL_KRIS = { 0.39, 0.30, 0.56 }
local HALL_TORIEL = { 0.39, 0.31, 0.68 }

local function tenna(cutscene, n, lines, opts)
    -- (each line of his starts with the same voice clip from the video)
    Assets.playSound("weird/tenna_" .. n)
    for i, l in ipairs(lines) do
        local o = { top = true }
        if opts and opts[i] then for k, v in pairs(opts[i]) do o[k] = v end end
        cutscene:text(l[1], l[2], "tenna", o)
    end
end

return {
    ---@param cutscene WorldCutscene
    start = function(cutscene)
        for _, id in ipairs({ "kris", "susie", "ralsei" }) do
            local c = cutscene:getCharacter(id)
            if c then c.visible = false end
        end
        if Game.world.music then Game.world.music:stop() end
        local set = WeirdStage()
        Game.world:addChild(set)
        local kris = set:addPerson("kris", KRIS_WALK, -104, 364, HALL_KRIS)
        local toriel = set:addPerson("toriel", TORIEL_WALK, -139, 370, HALL_TORIEL, -4)
        kris.z, toriel.z = 0, -1

        -- (9.4) fade in; they walk in from the left (81.6 px/s) and stop at 15.5
        cutscene:wait(0.3)
        Game.world.timer:tween(0.35, set, { fade = 0 })
        set:walkTo("kris", 394, 364, 81.6)
        set:walkTo("toriel", 359, 370, 81.6)
        -- (12.5-15.5) the camera follows them
        cutscene:wait(3.1)
        set:panTo(244, 190, 3.0)
        cutscene:wait(3.0)

        -- (15.6) Tenna, still off to the right
        cutscene:wait(0.1)
        tenna(cutscene, 1, {
            { "* KSSSHH-", "static" },
            { "* Why if it isn't my two\nshining stars!", "smile" },
        }, { { auto = true } })
        -- (18.5-20.5) over to him
        set:panTo(544, 190, 2.0)
        cutscene:wait(2.25)
        tenna(cutscene, 2, {
            { "* KSS", "static" },
            { "* You're just in time for your\nsecond take on the:\n\"Fight Against A Dopple\" role.", "smile" },
        }, { { auto = true } })
        tenna(cutscene, 3, { { "* And don't you worry, Kris!", "eyes" } })
        tenna(cutscene, 4, { { "* Your mom will play as your\nsidekick since your \"friend\"\ncouldn't attend in time.", "smile" } })
        tenna(cutscene, 5, { { "* So get your caboose up on\nstage and let's get this\nstory going!", "smile" } })

        -- (35.0-37.0) up to the stage; they head for the stairs meanwhile
        set:panTo(545, 9, 2.0)
        set:walkTo("kris", 580, 266, 71)
        set:walkTo("toriel", 547, 277, 71)
        cutscene:wait(2.0)
        set.on_stage = true
        kris.tint, toriel.tint = { 1, 1, 1 }, { 1, 1, 1 }
        -- (37.4-39.4) up the stairs onto the stage
        cutscene:wait(function() return not kris.walk and not toriel.walk end)
        set:walkTo("kris", 629, 158, 60)
        set:walkTo("toriel", 600, 183, 54)
        cutscene:wait(function() return not kris.walk and not toriel.walk end)
        cutscene:wait(0.2)

        -- (39.6) Mimiquin's call
        tenna(cutscene, 6, {
            { "* KSSSHH", "static" },
            { "* MIMIQUIN!!\n* You're up!", "yell" },
        }, { { auto = true } })
        -- (42.0-42.7) it slides in from the right
        local mimi = set:addPerson("mimiquin", { "weird/hall/mimiquin" }, 545 + 320, 9 + 164)
        mimi.slide = { fx = mimi.x, tx = 545 + 200, t = 0, time = 0.72 }
        cutscene:wait(1.0)
        tenna(cutscene, 7, {
            { "* KSS", "static" },
            { "* Now let's get this right this\ntime!", "smile" },
        }, { { auto = true } })
        -- (45.6) showtime: the stage washes out white, then silence
        Assets.playSound("weird/tenna_8")
        cutscene:text("* IT'S SHOWTIME!!", "smile", "tenna", { top = true, auto = true, wait = false })
        Game.world.timer:tween(0.8, set, { white = 1 })
        cutscene:wait(2.0)
        cutscene:wait(function() return not cutscene.textbox or cutscene.textbox:isDone() end)
        if cutscene.textbox then cutscene.textbox:remove(); cutscene.textbox = nil end

        -- (47.9) the battle: Kris alone (Toriel stands to the side); afterwards the party is put back
        local saved = Game.party
        Game.party = { Game:getPartyMember("kris") }
        local kchar = Game:getPartyMember("kris")
        kchar:setHealth(kchar:getStat("health"))
        cutscene:startEncounter("weird_mimiquin", false)
        Game.party = saved
        kchar:setHealth(kchar:getStat("health"))
        set.white = 0
        set.fade = 1
        -- (104-118) black: "Kris begged for help", then "Toriel Used Flare"
        cutscene:wait(1.5)
        Assets.playSound("weird/beg")
        local beg = WeirdCard("", "Kris begged for help", { y = 436, auto = 4.0, plain = true })
        Game.world:addChild(beg)
        cutscene:wait(function() return beg.done end)
        beg:remove()
        cutscene:wait(3.5)
        local flare = WeirdCard("", "Toriel Used [color:red]Flare", { y = 222, auto = 2.2, plain = true, big = true })
        Game.world:addChild(flare)
        cutscene:wait(function() return flare.done end)
        flare:remove()
        cutscene:wait(0.5)
        local card = WeirdCard("WEIRD ROUTE", "The rest of the route (Toriel and Tenna, Pete,\nand the battle with VB) is still being built.\n\nBack to the title menu...")
        Game.world:addChild(card)
        cutscene:wait(function() return card.done end)
        card:remove()
        set:remove()
        return cutscene:gotoCutscene("pete_menu", "start")
    end,
}
