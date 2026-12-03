-- Weird route, part 3 (video 232.42-376.0): Kris alone; the walk through the wrecked hall to the
-- backstage; Pete, drained of colour, waiting on the stage; the "Bullseye!" that never happens;
-- "BUT MINE WILL-"; and what's left of Pete giving way to VB. Like part 2 it runs on the video's
-- clock with the video's recording, with the game's own textboxes at the video's times. The
-- picture is played back from the video (tools/vidcut.py: vid/p3a, vid/p3c) except the walk,
-- which is the hall stitched from the video with Kris walking over it (WeirdPano).
local T0 = 232.42
local T1 = 376.0

-- { start, typed by, text } (Pete; no portrait)
local PAGES = {
    { 259.670, 262.753, "* Well, well, well.\n* Look what the cat dragged in!" },
    { 268.420, 272.378, "* I don't know if I should thank\nyou for making my job easier.\n* Or get mad for being too late." },
    { 273.670, 277.378, "* But why should that matter now.\n* I no longer have any interest for\nrevenge anymore." },
    { 279.295, 281.420, "* The only thing that interests me\nnow, is [color:red]YOU[color:reset]!" },
    { 285.337, 288.545, "* I've been yearning for a duel till\nthe end.\n* So what do you say?" },
    { 290.950, 292.450, "* Let the ashes flow from our grand\nduel!" },
    { 307.003, 307.100, "* ..." },
    { 308.750, 311.295, "* You know what.\n* How about we make this interesting." },
    { 312.753, 314.795, "* Put your friend aside, and I will put\nmine." },
    { 316.503, 318.253, "* Let's raise the stakes where the\nwinner gets it all!" },
    { 319.670, 321.128, "* Not that your victory will matter\nanyways." },
    { 322.378, 324.878, "* BUT MINE WILL." },
    { 328.045, 331.170, "* So show me...\n* Our little game of pretend is over." },
    { 332.795, 336.250, "* Show yourself already.\n* We both know your friend never\nbelonged to you." },
    { 344.230, 347.128, "* That's more like it!\n* And since you're so cooperative." },
    { 348.587, 349.670, "* Allow my friend introduce you..." },
    { 350.837, 351.700, "* To [color:red]ME[color:reset]." },
    { 366.462, 368.503, "* As the years go by our duel will echo\nthrough the burnt halls." },
    { 370.962, 372.295, "* And if there's one thing for certain..." },
}
local CLOSES = { 264.295, 282.920, 289.837, 294.400, 325.295, 337.750, 353.400, 370.128, 375.620 }

local function visibleLength(text)
    return #(text:gsub("%[[^%]]*%]", ""))
end

return {
    ---@param cutscene WorldCutscene
    start = function(cutscene)
        local world = Game.world
        local scene = Object(0, 0)
        scene:setParallax(0, 0)
        scene.layer = WORLD_LAYERS["below_textbox"] or 900
        world:addChild(scene)
        local black = Rectangle(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
        black:setColor(0, 0, 0)
        black.layer = 0
        scene:addChild(black)

        local music = world.music
        music:play("weird_scene3", 1, 1)
        music:setLooping(false)
        local started = love.timer.getTime()
        local function vt()
            local p = music.source and music:isPlaying() and music:tell() or nil
            if p and p > 0 then return T0 + p end
            return T0 + (love.timer.getTime() - started)
        end

        local events = {}
        local function at(t, fn) table.insert(events, { t, fn, #events }) end
        local function add(obj, z) obj.layer = z; scene:addChild(obj); return obj end

        local a, pano, c
        at(T0, function() a = add(WeirdVideo("p3a", vt), 5) end)
        -- (242.98-243.75) the hall comes up out of the dark
        at(242.98, function()
            a:remove()
            pano = add(WeirdPano("weird/hall/wrecked", "hall", vt), 5)
            Game.world.timer:tween(0.77, pano, { fade = 0 }, "out-quad")
        end)
        at(267.6, function()
            c = add(WeirdVideo("p3c", vt), 6)
        end)
        at(267.7, function() if pano then pano:remove() end end)

        for _, p in ipairs(PAGES) do
            at(p[1], function()
                local speed = visibleLength(p[3]) / math.max(0.05, (p[2] - p[1])) / 30
                cutscene:text(string.format("[voice:silent][speed:%.3f]", speed) .. p[3], nil, nil,
                    { top = false, wait = false, advance = false, skip = false, talk = false })
            end)
        end
        for _, t in ipairs(CLOSES) do at(t, function() cutscene:closeText() end) end

        table.sort(events, function(x, y) if x[1] == y[1] then return x[3] < y[3] end return x[1] < y[1] end)
        for _, e in ipairs(events) do
            cutscene:wait(function() return vt() >= e[1] end)
            e[2]()
        end
        cutscene:wait(function() return vt() >= T1 end)
        music:stop()
        cutscene:closeText()
        scene:remove()

        cutscene:wait(0.5)
        local card = WeirdCard("WEIRD ROUTE", "The battle with VB (and the rest of the route)\nis still being built.\n\nBack to the title menu...")
        Game.world:addChild(card)
        cutscene:wait(function() return card.done end)
        card:remove()
        return cutscene:gotoCutscene("pete_menu", "start")
    end,
}
