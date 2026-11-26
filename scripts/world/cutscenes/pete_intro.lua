-- Intro cutscene for the Pete n VB fight, transcribed from the reference video (0:00 - 2:56).
-- Lines marked TODO were cut off or not visible in the recording.

local function blackScreen(alpha)
    local rect = Rectangle(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
    rect:setColor(0, 0, 0)
    rect:setParallax(0, 0)
    rect.alpha = alpha or 1
    Game.world:spawnObject(rect, "below_ui")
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

-- Builds the locked-up door in the middle of the screen. Returns the door and its locks/chains/boards.
local function buildDoor()
    local cx, cy = SCREEN_WIDTH / 2, 190
    -- Back to front: door, boards, caution tape, chains + lock
    local door = piece("world/door/door_1", cx, cy, 0)
    local bits = {
        piece("world/door/boards", cx, cy - 10, 1),
        piece("world/door/tape", cx, cy, 2),
        piece("world/door/chain_lock", cx - 6, cy + 20, 3),
    }
    return door, bits
end

return {
    ---@param cutscene WorldCutscene
    start = function(cutscene)
        local kris = cutscene:getCharacter("kris")
        local susie = cutscene:getCharacter("susie")
        local ralsei = cutscene:getCharacter("ralsei")

        cutscene:detachFollowers()
        cutscene:detachCamera()

        -- Party in position on the set (hidden behind the black screen for now)
        kris:setPosition(cutscene:getMarker("spawn"))
        if susie then susie:setPosition(cutscene:getMarker("susie")) end
        if ralsei then ralsei:setPosition(cutscene:getMarker("ralsei")) end
        for _, chara in ipairs({ kris, susie, ralsei }) do
            if chara then chara:setFacing("right") end
        end

        local px, py = cutscene:getMarker("pete")
        local pete = cutscene:spawnNPC("pete", px, py)
        pete:setFacing("left")

        ------------------------------------------------------------------
        -- 1. Pitch black + the locked door
        ------------------------------------------------------------------
        local black = blackScreen(1)

        cutscene:text("* Over there, lil' partner![wait:5]\n* My humble abode is just up\nahead!")

        local door, bits = buildDoor()
        door.alpha = 0
        for _, b in ipairs(bits) do b.alpha = 0 end
        Game.world.timer:tween(0.6, door, { alpha = 1 })
        for _, b in ipairs(bits) do Game.world.timer:tween(0.6, b, { alpha = 1 }) end
        cutscene:wait(0.7)

        while true do
            local choice = cutscene:choicer({ "Use Key", "Do Not" })
            if choice == 1 then break end
            -- TODO: the video only shows "Use Key". Replace with whatever "Do Not" does in the original.
            cutscene:text("* C'mon now,[wait:5] partner.[wait:5]\n* It ain't gonna open itself.")
        end

        cutscene:text("* (You put the Janitor's Key up to a random lock)")

        -- Locks glow, then everything falls off
        Assets.playSound("sparkle_glock")
        door:flash()
        for _, b in ipairs(bits) do b:flash() end
        cutscene:wait(0.6)

        Assets.playSound("locker")
        for i, b in ipairs(bits) do
            b:setPhysics({
                speed_x = MathUtils.random(-6, 6),
                speed_y = MathUtils.random(-8, -3),
                gravity = 0.8,
                spin = MathUtils.random(-0.2, 0.2),
            })
            b:fadeOutAndRemove(1.2)
        end
        -- The little bandaid on the door drops to the floor
        local bandaid = piece("world/door/bandaid/bandaid", door.x - 40, door.y + 110, 4)
        bandaid:play(0.1, false)
        bandaid:setPhysics({ speed_y = 1, gravity = 0.5 })
        bandaid:fadeOutAndRemove(1.2)
        cutscene:wait(1.2)

        -- Door opens, camera "zooms" in through it
        Assets.playSound("dooropen")
        door:setSprite("world/door/door")
        door:play(0.08, false)
        cutscene:wait(0.8)
        Game.world.timer:tween(0.8, door, { scale_x = 12, scale_y = 12 }, "in-cubic")
        cutscene:wait(0.8)
        door:remove()

        ------------------------------------------------------------------
        -- 2. Pete's set (dim at first, then the lights come on)
        ------------------------------------------------------------------
        black.alpha = 0.55
        cutscene:wait(0.8)
        Assets.playSound("noise")
        black:remove()
        cutscene:wait(0.5)

        pete:setFacing("down")
        cutscene:text("* My home...")
        pete:setAnimation("back_idle")
        cutscene:text("* It's been ages since I last\nsaw my ol abode.")
        cutscene:text("* Yeah it's very...", "neutral", "susie")
        cutscene:text("* ...", "suspicious", "susie")
        cutscene:text("* Colorful?", "nervous", "susie")
        cutscene:text("* Isn't it a beaut?[wait:5]\n* Thought I'd never see this\nplace ever again...")
        cutscene:text("* If it weren't for you...[wait:5]\nlil' partner.")
        cutscene:text("* I just can't believe it.")

        pete:setAnimation("turn")
        cutscene:text("* Can't believe that you're so\n[wait:10][shake:1]S T U P I D")

        -- He draws and fires
        pete:setAnimation("shoot")
        cutscene:wait(0.5)

        ------------------------------------------------------------------
        -- 3. Ambush: Pete shoots, Kris shields (green SOUL)
        ------------------------------------------------------------------
        local ambush = ShieldAmbush()
        Game.world:spawnObject(ambush, "below_textbox")
        cutscene:wait(function() return ambush.done end)
        ambush:remove()

        pete:setAnimation("crouch")
        if susie then susie:setSprite("shock_right") end
        cutscene:text("* HEY![wait:5]\n* Did you just shoot at us?!", "teeth", "susie")
        cutscene:text("* ...")
        if susie then susie:resetSprite() end
        cutscene:text("* What the hell?!", "angry", "susie")
        pete:setAnimation("talk")
        cutscene:text("* Isn't it obvious?[wait:5]\n* I need you filthy Lightners\nout of my way.")
        cutscene:text("* You see, I originally had\nsome other plans before I\nmet you, Kris.")
        pete:setAnimation("aim")
        cutscene:text("* Left me no choice but to\nbring you here...")
        cutscene:text("* You said you were some\n\"Great Vigilante\".", "annoyed", "susie")
        cutscene:text("* And that speech about\nreturning to the west to\nlive freely again?", "concern", "ralsei")
        pete:setAnimation("crouch")
        cutscene:text("* ...")
        pete:setAnimation("talk_b")
        cutscene:text("* Did y'all really believe in\nall that nonsense")
        pete:setAnimation("aim")
        cutscene:shakeCamera(4)
        cutscene:text("* [font:main_mono,40]IDIOTS!!!!!")
        pete:setAnimation("talk")
        cutscene:text("* This whole studio is FILLED\nwith actors!")
        cutscene:text("* I used to be one, but they threw\nme out when they CANCELLED\nmy show...")
        pete:setAnimation("crouch")
        cutscene:text("* You see,")
        cutscene:text("* You see, I'd 100% understand\ntheir decision and move on\nwith my life...")
        cutscene:text("* But this show...")
        cutscene:text("* Meant everything to my\ncreator...")
        -- TODO: Ralsei's line is cut off in the video ("I'm really so..."); finish it.
        cutscene:text("* I'm really so-", "concern", "ralsei")
        pete:setAnimation("aim")
        cutscene:shakeCamera(4)
        cutscene:text("* [font:main_mono,40]SHUTUP!!!!!")
        pete:setAnimation("talk_b")
        cutscene:text("* I was left to rot all by\nmyself...")
        cutscene:text("* But little did they know,")
        cutscene:text("* I was never alone.")
        cutscene:text("* And I can tell you weren't\nalone out there either,")
        cutscene:text("* We all got a friend inside of\nus.[wait:5]\n* And I'd like to meet yours.")

        ------------------------------------------------------------------
        -- 4. White-out and into the battle
        ------------------------------------------------------------------
        local white = Rectangle(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
        white:setColor(1, 1, 1)
        white:setParallax(0, 0)
        white.alpha = 0
        Game.world:spawnObject(white, "below_textbox")
        Assets.playSound("camera_flash")
        Game.world.timer:tween(0.3, white, { alpha = 1 })
        cutscene:wait(0.5)

        cutscene:text("* Just smile to the camera,\nLightner.")
        cutscene:text("* Or should I say...[wait:10]\nPartner.")
        cutscene:text("* Let's re-imagine what this\nstudio couldn't.")

        Game:setFlag("petevb_intro_done", true)

        white:remove()
        cutscene:startEncounter("pete_vb", true, pete)

        cutscene:attachCamera()
        cutscene:attachFollowers()
    end,
}
