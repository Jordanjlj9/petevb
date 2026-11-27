-- Intro cutscene for the Pete n VB fight, transcribed from the intro recording (0:00 - 2:48).
-- Every line, speaker and portrait is taken from the recording. Lines marked TODO were
-- cut off or not shown.

local function overlay(r, g, b, alpha, layer)
    local rect = Rectangle(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
    rect:setColor(r, g, b)
    rect:setParallax(0, 0)
    rect.alpha = alpha or 1
    Game.world:spawnObject(rect, layer or "below_ui")
    return rect
end

local function piece(path, x, y, layer, rot, scale)
    local spr = Sprite(path, x, y)
    spr:setOrigin(0.5, 0.5)
    spr:setScale(scale or 2)
    spr.rotation = rot or 0
    spr:setParallax(0, 0)
    -- Explicit layers so later pieces always draw in front of earlier ones
    Game.world:spawnObject(spr, WORLD_LAYERS["ui"] + (layer or 0))
    return spr
end

-- The locked-up door in the middle of the screen. Back to front: door, boards, tape, chains + lock.
local function buildDoor()
    local cx, cy = SCREEN_WIDTH / 2, 205
    local door = piece("world/door/door_1", cx, cy, 0)
    local bits = {
        piece("world/door/boards", cx, cy - 10, 1),
        piece("world/door/tape", cx, cy, 2),
        piece("world/door/chain_lock", cx - 6, cy + 20, 3),
    }
    return door, bits
end

-- Big shouted text inside the textbox ("IDIOTS!!!!!", "SHUTUP!!!!!")
local function shout(cutscene, word)
    cutscene:shakeCamera(4)
    cutscene:text("* [font:main_mono,64]" .. word)
end

-- "Lights" / "Camera" / "ACTION!" captions on the white screen
local function caption(text, x, y, size, color)
    local obj = Object(x, y)
    obj:setParallax(0, 0)
    obj.alpha = 0
    local font = Assets.getFont("main_mono", size)
    obj.draw = function(o)
        love.graphics.setFont(font)
        Draw.setColor(color[1], color[2], color[3], o.alpha)
        love.graphics.print(text, 0, 0)
        Draw.setColor(1, 1, 1, 1)
    end
    Game.world:spawnObject(obj, "above_ui")
    return obj
end

local function silhouette(path, x, y)
    local spr = Sprite(path, x, y)
    spr:setOrigin(0.5, 1)
    spr:setScale(2)
    spr:setParallax(0, 0)
    spr:setColor(0, 0, 0)
    spr.alpha = 0
    spr:play(0.2, true)
    Game.world:spawnObject(spr, "above_ui")
    return spr
end

return {
    ---@param cutscene WorldCutscene
    start = function(cutscene)
        local kris = cutscene:getCharacter("kris")
        local susie = cutscene:getCharacter("susie")
        local ralsei = cutscene:getCharacter("ralsei")
        local party = { kris, susie, ralsei }

        cutscene:detachFollowers()
        cutscene:detachCamera()

        -- Everyone in place on the set (hidden for now)
        kris:setPosition(cutscene:getMarker("spawn"))
        if susie then susie:setPosition(cutscene:getMarker("susie")) end
        if ralsei then ralsei:setPosition(cutscene:getMarker("ralsei")) end
        for _, chara in ipairs(party) do
            if chara then chara:setFacing("right"); chara.visible = false end
        end

        local px, py = cutscene:getMarker("pete")
        local pete = cutscene:spawnNPC("pete", px, py)
        pete:setAnimation("back_idle")
        pete.visible = false

        ------------------------------------------------------------------
        -- 1. Pitch black, the locked door
        ------------------------------------------------------------------
        local black = overlay(0, 0, 0, 1)

        cutscene:wait(1.5)
        cutscene:text("* Over there, lil' partner![wait:5]\n* My humble abode is just up\nahead!")

        while true do
            local choice = cutscene:choicer({ "Use Key", "Do Not" })
            if choice == 1 then break end
            -- TODO: the recording only shows "Use Key". Replace with what "Do Not" really does.
            cutscene:text("* C'mon now,[wait:5] partner.[wait:5]\n* It ain't gonna open itself.")
        end

        -- The door fades in from above while the line types out
        local door, bits = buildDoor()
        local all = { door, bits[1], bits[2], bits[3] }
        for _, p in ipairs(all) do
            p.alpha = 0
            p.y = p.y - 60
            Game.world.timer:tween(0.8, p, { alpha = 1, y = p.y + 60 }, "out-quad")
        end
        cutscene:text("* (You put the Janitor's Key up to a random\nlock)")
        cutscene:wait(0.6)

        -- Everything glows white, then flies off
        Assets.playSound("sparkle_glock")
        for _, p in ipairs(all) do p:flash() end
        cutscene:wait(0.4)

        Assets.playSound("locker")
        local flings = {
            { 7, -9, 0.15 },   -- boards: up and right
            { 6, -7, 0.12 },   -- tape: up and right
            { -6, -2, -0.1 },  -- chains + lock: down and left
        }
        for i, b in ipairs(bits) do
            b:setPhysics({ speed_x = flings[i][1], speed_y = flings[i][2], gravity = 0.9, spin = flings[i][3] })
            b:fadeOutAndRemove(1.0)
        end
        cutscene:wait(1.2)

        -- The little bandaid on the door peels off and drops
        local bandaid = piece("world/door/bandaid/bandaid", door.x - 40, door.y + 110, 4)
        bandaid:play(0.1, false)
        bandaid:setPhysics({ speed_y = 1, gravity = 0.5 })
        bandaid:fadeOutAndRemove(1.2)
        cutscene:wait(1.6)

        -- Door swings open, and we go through it
        Assets.playSound("dooropen")
        door:setSprite("world/door/door")
        door:play(0.08, false)
        cutscene:wait(0.9)
        Game.world.timer:tween(0.8, door, { scale_x = 12, scale_y = 12 }, "in-cubic")
        cutscene:wait(0.8)
        door:remove()
        cutscene:wait(0.6)

        ------------------------------------------------------------------
        -- 2. Pete's set: dark and empty at first, then the lights come on
        ------------------------------------------------------------------
        black.alpha = 0.45
        cutscene:wait(1.6)
        Assets.playSound("noise")
        black:remove()
        for _, chara in ipairs(party) do if chara then chara.visible = true end end
        pete.visible = true
        cutscene:wait(0.6)

        cutscene:text("* My home...")
        cutscene:text("* It's been ages since I last\nsaw my ol abode.")
        cutscene:text("* Yeah it's very...", "neutral", "susie")
        cutscene:text("* ...", "neutral", "susie")
        cutscene:text("* Colorful?", "nervous", "susie")
        cutscene:text("* Isn't it a beaut?[wait:5]\n* Thought I'd never see this\nplace ever again...")
        cutscene:text("* If it weren't for you...[wait:10]\nlil' partner.")
        cutscene:text("* I just can't believe it.")

        pete:setAnimation("turn")
        cutscene:text("* Can't believe that you're so\n[wait:10]S T U P I D")

        ------------------------------------------------------------------
        -- 3. He draws on them
        ------------------------------------------------------------------
        Assets.playSound("alert")
        pete:setAnimation("shoot")
        if susie then susie:setSprite("battle/attackready") end
        cutscene:wait(0.25)
        local grey = overlay(0, 0, 0, 0.5, "above_events")
        local stars = Object(pete.x - 24, pete.y - 170)
        stars.draw = function()
            love.graphics.setFont(Assets.getFont("main_mono", 20))
            Draw.setColor(1, 0.9, 0.2, 1)
            love.graphics.print("***", 0, 0)
            Draw.setColor(1, 1, 1, 1)
        end
        Game.world:spawnObject(stars, "above_events")
        cutscene:wait(0.35)

        -- Ambush: green SOUL + shield
        local ambush = ShieldAmbush()
        Game.world:spawnObject(ambush, "below_textbox")
        cutscene:wait(function() return ambush.done end)
        ambush:remove()
        grey:remove()
        stars:remove()

        pete:setAnimation("crouch")
        if susie then susie:resetSprite(); susie:setFacing("right") end
        cutscene:text("* HEY![wait:5]\n* Did you just shoot at us?!", "teeth", "susie")
        cutscene:text("* ...")
        -- Susie whips out her axe
        if susie then
            Assets.playSound("weaponpull_fast")
            susie:setSprite("battle/attackready")
        end
        cutscene:text("* What the hell?![wait:5]\n* Why?!?!?!?!", "teeth", "susie")
        if susie then susie:resetSprite(); susie:setFacing("right") end
        pete:setAnimation("talk")
        cutscene:text("* Isn't it obvious?[wait:5]\n* I need you filthy Lightners\nout of my way.")
        cutscene:text("* You see, I originally had\nsome other plans before I\nmet you, Kris.")
        cutscene:text("* And when I realized there\nwere more of you...")
        pete:setAnimation("aim")
        cutscene:text("* Left me no choice but to\nbring you here...")
        cutscene:text("* Plans? What plans?!", "teeth", "susie")
        cutscene:text("* You said you were some\n\"Great Vigilante\".", "annoyed", "susie")
        cutscene:text("* Where you save the ones in\nneed?", "concern", "ralsei")
        cutscene:text("* And that speech about\nreturning to the west to\nlive freely again?", "concern", "ralsei")
        pete:setAnimation("crouch")
        cutscene:text("* ...")
        cutscene:text("* Did y'all really believe in\nall that nonsense?")
        pete:setAnimation("aim")
        if susie then susie:setSprite("battle/attackready") end
        shout(cutscene, "IDIOTS!!!!!")
        if susie then susie:resetSprite(); susie:setFacing("right") end
        cutscene:text("* This whole studio is FILLED\nwith actors!")
        cutscene:text("* I used to be one, but they\nthrew me out when they\nCANCELLED my show...")
        pete:setAnimation("crouch")
        cutscene:text("* You see,[wait:15] I'd 100% understand\ntheir decision and move on\nwith my life...")
        cutscene:text("* But this show...")
        cutscene:text("* Meant everything to my\ncreator...")
        cutscene:text("* I'm really sorry to hear\nthat, Mr. Pe-", "concern", "ralsei")
        pete:setAnimation("aim")
        if susie then susie:setSprite("battle/attackready") end
        shout(cutscene, "SHUTUP!!!!!")
        if susie then susie:resetSprite(); susie:setFacing("right") end
        pete:setAnimation("crouch")
        cutscene:text("* I was left to rot all by\nmyself...")
        cutscene:text("* But little did they know,\nI was never alone.")
        cutscene:text("* And I can tell you weren't\nalone out there either, Kris.")
        pete:setAnimation("talk")
        cutscene:text("* We all got a friend inside of\nus.[wait:5]\n* And I'd like to meet yours.")

        ------------------------------------------------------------------
        -- 4. Camera pans up into white
        ------------------------------------------------------------------
        local white_above = Rectangle(-200, -900, SCREEN_WIDTH + 400, 900)
        white_above:setColor(1, 1, 1)
        Game.world:spawnObject(white_above, "below_ui")
        local cam = Game.world.camera
        cam.keep_in_bounds = false
        local cx, cy = cam.x, cam.y
        Game.world.timer:tween(1.4, cam, { y = cy - 520 }, "in-out-quad")
        cutscene:wait(1.6)

        -- Keep the box at the bottom like the video (Kris is off-screen now)
        cutscene:setTextboxTop(false)
        cutscene:text("* Just smile to the camera,\nLightner.")
        cutscene:text("* Or should I say...[wait:10]\nPartner.")
        cutscene:text("* Let's re-imagine what this\nstudio couldn't.")

        -- Lights... Camera... ACTION!
        local white = overlay(1, 1, 1, 1, "above_events")
        local s_kris = silhouette("party/kris/dark/battle/idle", 112, 200)
        local s_susie = silhouette("party/susie/dark/battle/idle", 106, 280)
        local s_ralsei = silhouette("party/ralsei/dark/battle/idle", 112, 345)
        local c1 = caption("Lights", 250, 205, 24, { 0.8, 0.8, 0.8 })
        local c2 = caption("Camera", 210, 280, 28, { 0.3, 0.3, 0.3 })
        local c3 = caption("ACTION!", 140, 260, 56, { 0, 0, 0 })
        cutscene:setTextboxTop(nil)

        s_kris.alpha = 1; c1.alpha = 1
        Assets.playSound("noise")
        cutscene:wait(0.3)
        c1.alpha = 0; s_susie.alpha = 1; c2.alpha = 1
        Assets.playSound("noise")
        cutscene:wait(0.3)
        c2.alpha = 0; s_ralsei.alpha = 1; c3.alpha = 1
        Assets.playSound("impact")
        cutscene:wait(0.3)
        Game.world.timer:tween(0.3, c3, { alpha = 0 })
        cutscene:wait(0.5)

        Game:setFlag("petevb_intro_done", true)

        cutscene:startEncounter("pete_vb", false)

        for _, o in ipairs({ white, white_above, s_kris, s_susie, s_ralsei, c1, c2, c3 }) do o:remove() end
        cam.y = cy
        cam.keep_in_bounds = true
        cutscene:attachCamera()
        cutscene:attachFollowers()
    end,
}
