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
    local cx, cy = SCREEN_WIDTH / 2, 242
    local door = piece("world/door/door_1", cx, cy, 0)
    local bits = {
        -- (video 10.5: the tape runs under the boards; the chains and lock sit a little higher,
        -- over everything)
        piece("world/door/boards", cx, cy - 10, 2),
        piece("world/door/tape", cx, cy, 1),
        piece("world/door/chain_lock", cx - 6, cy + 2, 3),
    }
    -- (video) the band-aid is stuck on the door from the start, low on the left; it only peels
    -- off at the very end (14.15) once everything else has fallen away
    local bandaid = piece("world/door/bandaid/bandaid", cx - 30, cy + 106, 0.5)
    bandaid:setFrame(1)
    return door, bits, bandaid
end

-- One hop straight up and down (sprite only, so they stay where they stand), 10 frames at 24 fps
local HOP = 10 / 24
local function hop(chara, delay, height, on_start, on_land)
    if not chara then return end
    Game.world.timer:after(delay, function()
        if on_start then on_start() end
        local t = 0
        Game.world.timer:during(HOP, function()
            t = t + DT
            local k = math.min(1, t / HOP)
            chara.sprite.y = -height * 4 * k * (1 - k)
        end, function()
            chara.sprite.y = 0
            if on_land then on_land() end
        end)
    end)
end

-- Big shouted text inside the textbox ("IDIOTS!!!!!", "SHUTUP!!!!!")
-- (full video 113.63 / 134.49) The shout makes all three jump out of their skins, one a frame
-- after the other: Kris (27 px), Susie in her shocked pose (36 px; she stays shocked until the box
-- closes) and Ralsei, hands up, popping up from behind the box (37 px). Measured frame by frame.
local function shout(cutscene, word)
    Assets.playSound("impact") -- recording 113.75 / 134.62
    cutscene:shakeCamera(4)
    local kris, susie, ralsei = cutscene:getCharacter("kris"), cutscene:getCharacter("susie"), cutscene:getCharacter("ralsei")
    hop(kris, 0, 27)
    hop(susie, 1 / 24, 36, function()
        susie.sprite:setCustomSprite("party/susie/dark/shock_right", -20, -3)
    end)
    hop(ralsei, 2 / 24, 37, function()
        ralsei.sprite:setCustomSprite("party/ralsei_shock", -6, 7)
    end, function()
        ralsei:resetSprite()
    end)
    -- (video) the box comes up all at once: a normal "*", then the word stretched to fill the
    -- box (its letters 44 px wide and 113 px tall, from x 100, ink top at y 347), each letter
    -- jittering up and down a few px
    local wait = cutscene:text("[voice:pete]* [instant]", nil, nil, { wait = false })
    local font = Assets.getFont("main_mono", 32)
    local big = Object(0, 0)
    big:setParallax(0, 0)
    big.layer = WORLD_LAYERS["above_textbox"]
    local jitter, next_jitter = {}, 0
    big.draw = function()
        if RUNTIME >= next_jitter then
            next_jitter = RUNTIME + 1 / 12
            for i = 1, #word do jitter[i] = love.math.random(-4, 3) end
        end
        love.graphics.setFont(font)
        Draw.setColor(1, 1, 1, 1)
        local x = 100
        for i = 1, #word do
            local ch = word:sub(i, i)
            love.graphics.print(ch, x, 347 - 6 * 5.6 + (jitter[i] or 0), 0, 2.9, 5.6)
            x = x + font:getWidth(ch) * 2.9
        end
    end
    Game.world:addChild(big)
    cutscene:wait(wait)
    big:remove()
    if susie then susie:resetSprite(); susie:setFacing("right") end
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
    spr:setScale(2)
    spr:setParallax(0, 0)
    spr:setColor(0, 0, 0)
    spr.alpha = 0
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
        pete:setFacing("right")
        pete.visible = false

        ------------------------------------------------------------------
        -- 1. Pitch black, the locked door
        ------------------------------------------------------------------
        local black = overlay(0, 0, 0, 1)

        cutscene:wait(1.5)
        cutscene:text("[voice:pete]* Over there, lil' partner![wait:5]\n* My humble abode is just up\nahead!")

        while true do
            local choice = cutscene:choicer({ "Use Key", "Do Not" })
            if choice == 1 then break end
            -- TODO: the recording only shows "Use Key". Replace with what "Do Not" really does.
            cutscene:text("[voice:pete]* C'mon now,[wait:5] partner.[wait:5]\n* It ain't gonna open itself.")
        end

        -- (video 7.25-8.0) the door fades in, in place, while the line types out
        local door, bits, bandaid = buildDoor()
        local all = { door, bits[1], bits[2], bits[3], bandaid }
        for _, p in ipairs(all) do
            p.alpha = 0
            Game.world.timer:tween(0.75, p, { alpha = 1 })
        end
        cutscene:text("* (You put the Janitor's Key up to a random\nlock)")
        cutscene:wait(0.5)

        -- (10.58) a rising "boost" sound; (10.75-11.35) the tape, boards and chains glow white...
        Assets.playSound("boost")
        local glows = {}
        for _, b in ipairs(bits) do
            local fx = b:addFX(ColorMaskFX({ 1, 1, 1 }, 0))
            table.insert(glows, fx)
            Game.world.timer:after(0.17, function() Game.world.timer:tween(0.6, fx, { amount = 1 }) end)
        end
        cutscene:wait(1.19)

        -- (11.77) ...then snap back to colour and fly off with a "bump": boards and tape up-right,
        -- chains down-left
        for _, fx in ipairs(glows) do fx.amount = 0 end
        Assets.playSound("bump")
        local flings = {
            { 9, -10, 0.12 },  -- boards
            { 8, -9, 0.1 },    -- tape
            { -7, 2, -0.12 },  -- chains + lock
        }
        for i, b in ipairs(bits) do
            b:setPhysics({ speed_x = flings[i][1], speed_y = flings[i][2], gravity = 1.0, spin = flings[i][3] })
        end
        -- (12.15-13.15) they don't vanish: the boards and tape go up and over and the chains drop,
        -- all falling right off the screen
        Game.world.timer:after(2.5, function()
            for _, b in ipairs(bits) do if not b:isRemoved() then b:remove() end end
        end)
        cutscene:wait(2.38)

        -- (14.15-14.9) last of all the band-aid peels off and tumbles down off the screen
        bandaid:play(0.1, true)
        local vy = 0
        Game.world.timer:during(1.2, function()
            vy = vy + 460 * DT
            bandaid.y = bandaid.y + vy * DT
            bandaid.x = bandaid.x - 160 * DT -- (it slides off to the left as it goes down)
            bandaid.rotation = bandaid.rotation - 3 * DT
        end, function() bandaid:remove() end)
        cutscene:wait(2.31)

        -- (16.46-18.0) the door swings open, we move in through it and everything goes black
        Assets.playSound("dooropen")
        door:setSprite("world/door/door")
        door:play(1 / 15, false)
        cutscene:wait(0.75)
        Game.world.timer:tween(1.0, door, { scale_x = 3.2, scale_y = 3.2, alpha = 0 }, "in-quad")
        cutscene:wait(1.25)
        door:remove()

        ------------------------------------------------------------------
        -- 2. Pete's set fades in from black (18.75-20.5), Pete walks in from the left
        --    and stops at his spot (21-24.25); the party comes in behind him.
        ------------------------------------------------------------------
        Game.world.timer:tween(1.75, black, { alpha = 0 })
        cutscene:wait(2.0)
        black:remove()

        local home_x, home_y = pete.x, pete.y
        pete:setPosition(-30, home_y)
        pete.visible = true
        cutscene:walkTo(pete, home_x, home_y, 3.6, "right")
        cutscene:wait(1.1)
        local marks = { "spawn", "susie", "ralsei" }
        for i, chara in ipairs(party) do
            if chara then
                local mx, my = cutscene:getMarker(marks[i])
                chara:setPosition(-40, my)
                chara.visible = true
                cutscene:walkTo(chara, mx, my, 0.8, "right")
            end
        end
        cutscene:wait(function() return pete.x >= home_x - 1 end)
        pete:setFacing("right")
        cutscene:wait(0.3)

        -- (video) facing his home for "My home...", then round to face the party
        cutscene:text("[voice:pete]* My home...")
        pete:setFacing("left")
        cutscene:wait(0.35)
        cutscene:text("[voice:pete]* It's been ages since I last\nsaw my ol abode.")
        -- (the portraits "pv_i_..." are the animation's own, cut from the full video and lined up with it)
        cutscene:text("* Yeah it's very...", "pv_i_grin", "susie")
        cutscene:text("* ...", "pv_i_dots", "susie")
        cutscene:text("* Colorful?", "pv_i_colorful", "susie")
        -- looks at the party, then turns his back to admire the place
        pete:setFacing("down")
        cutscene:wait(0.77)
        pete:setFacing("up")
        cutscene:wait(0.83)
        pete:setAnimation("back_idle")
        cutscene:wait(0.5)
        cutscene:text("[voice:pete]* Isn't it a beaut?[wait:5]\n* Thought I'd never see this\nplace ever again...")
        cutscene:text("[voice:pete]* If it weren't for you...[wait:10]\nlil' partner.")
        cutscene:text("[voice:pete]* I just can't believe it.")

        cutscene:wait(0.45)
        pete:setAnimation("turn")
        cutscene:wait(0.5)
        -- the line stays up while he draws (the player never closes it)
        -- (52.59-53.49) "S T U P I D" isn't his usual hum: one short blip per letter, every 1/6 s
        -- (the blip is cut from the animation, 52.915)
        cutscene:text("[voice:pete]* Can't believe that you're so\n[voice:pete_stupid][speed:0.4]S T U P I D", nil, nil, { advance = false })
        cutscene:wait(function() return not (cutscene.textbox and cutscene.textbox:isTyping()) end)
        cutscene:wait(1.3)

        ------------------------------------------------------------------
        -- 3. He draws on them (54.80): three stars light up over his head, Susie and Ralsei
        --    jump, the room dims, BANG, hard cut to black.
        ------------------------------------------------------------------
        pete:setAnimation("draw")
        local stars = {}
        local function star(i, on)
            if not stars[i] then
                stars[i] = Sprite("ambush/star_off", pete.x - 45 + (i - 1) * 16, pete.y - 168)
                stars[i]:setScale(2)
                Game.world:spawnObject(stars[i], "above_events")
            end
            stars[i]:setSprite(on and "ambush/star_on" or "ambush/star_off")
        end
        cutscene:wait(0.05)
        star(1, false)
        cutscene:wait(0.15)
        star(1, true); star(2, false)
        cutscene:wait(0.05)
        if susie then susie:setSprite("shock_right") end
        if ralsei then ralsei:setSprite("surprised_down") end
        cutscene:wait(0.1)
        star(2, true); star(3, false)
        cutscene:wait(0.15)
        local grey = overlay(0, 0, 0, 0.5, "above_events")
        star(3, true)
        Assets.playSound("bigcut") -- recording 55.26
        cutscene:wait(1 / 30)

        -- BANG: the shell leaves the barrel with a little muzzle flash (one frame)
        local shot = Sprite("bullets/green_bullet_1", 331, 222)
        shot:setOrigin(68 / 98, 48 / 51)
        shot:setScale(0.33)
        shot:setParallax(0, 0)
        Game.world:spawnObject(shot, "above_events")
        local flash = Object(0, 0)
        flash:setParallax(0, 0)
        flash.draw = function()
            love.graphics.setLineStyle("rough")
            love.graphics.setLineWidth(2)
            Draw.setColor(1, 1, 0.85, 1)
            love.graphics.line(326, 208, 308, 191)
            love.graphics.line(313, 210, 300, 205)
            love.graphics.line(313, 223, 308, 225)
            love.graphics.line(325, 224, 308, 240)
            love.graphics.setLineWidth(1)
            Draw.setColor(1, 1, 1, 1)
        end
        Game.world:spawnObject(flash, "above_events")
        cutscene:wait(1 / 30)

        -- Ambush: green SOUL + shield
        cutscene:closeText()
        Assets.playSound("noise") -- the hard cut to black (55.42)
        shot:remove(); flash:remove(); grey:remove()
        for _, st in pairs(stars) do st:remove() end
        local ambush = ShieldAmbush()
        Game.world:spawnObject(ambush, "below_textbox")
        cutscene:wait(function() return ambush.done end)
        ambush:remove()

        -- (65.8) back in the room: he's crouched, the others are back to normal
        pete:setAnimation("crouch")
        if susie then susie:resetSprite(); susie:setFacing("right") end
        if ralsei then ralsei:resetSprite(); ralsei:setFacing("right") end
        cutscene:wait(0.5)
        cutscene:text("* HEY![wait:5]\n* Did you just shoot at us?!", "pv_i_hey", "susie")
        -- (68.9-71.0) the dots come slowly, then (71.4) "Yes."
        cutscene:text("[voice:pete]* [wait:15].[wait:12].[wait:36].")
        cutscene:text("[voice:pete]* Yes.", nil, nil, { wait = false })
        -- (72.0) while he says it, Susie swings her axe out (laz_c) and (72.89) slams it down
        cutscene:wait(0.55)
        if susie then
            Assets.playSound("laz_c")
            susie:setAnimation("battle/attack")
        end
        cutscene:wait(0.89)
        Assets.playSound("impact")
        cutscene:text("* What the hell?![wait:5]\n* Why?!?!?!?!", "pv_i_hey", "susie")
        -- he cackles before answering (his laugh, cut from the animation: 74.56-76.4); Susie
        -- keeps her axe out through it and lowers it as he starts talking (76.3)
        pete:setAnimation("laugh")
        Assets.playSound("petevb_laugh_short")
        cutscene:wait(1.7)
        if susie then susie:resetSprite(); susie:setFacing("right") end
        pete:setAnimation("crouch")
        cutscene:text("[voice:pete]* Isn't it obvious?[wait:5]\n* I need you filthy Lightners\nout of my way.")
        cutscene:text("[voice:pete]* You see, I originally had\nsome other plans before I\nmet you, Kris.")
        cutscene:text("[voice:pete]* And when I realized there\nwere more of you...")
        pete:setAnimation("aim")
        cutscene:text("[voice:pete]* Left me no choice but to\nbring you here...")
        cutscene:text("* Plans? What plans?!", "pv_i_plans", "susie")
        cutscene:text("* You said you were some\n\"Great Vigilante\".", "pv_i_vigilante", "susie")
        cutscene:text("* Where you save the ones in\nneed?", "pv_i_sad", "ralsei")
        cutscene:text("* And that speech about\nreturning to the west to\nlive freely again?", "pv_i_sad", "ralsei")
        pete:setAnimation("holster")
        cutscene:text("[voice:pete]* ...")
        cutscene:text("[voice:pete]* Did y'all really believe in\nall that nonsense?")
        pete:setAnimation("aim")
        shout(cutscene, "IDIOTS!!!!!")
        cutscene:text("[voice:pete]* This whole studio is FILLED\nwith actors!")
        cutscene:text("[voice:pete]* I used to be one, but they\nthrew me out when they\nCANCELLED my show...")
        pete:setAnimation("holster")
        cutscene:text("[voice:pete]* You see,[wait:15] I'd 100% understand\ntheir decision and move on\nwith my life...")
        cutscene:text("[voice:pete]* But this show...")
        cutscene:text("[voice:pete]* Meant everything to my\ncreator...")
        -- (cut off: the shout comes in the moment the line is out, no button press)
        cutscene:text("* I'm really sorry to hear\nthat, Mr. Pe-", "pv_i_sorry", "ralsei", { auto = true })
        pete:setAnimation("aim")
        shout(cutscene, "SHUTUP!!!!!")
        pete:setAnimation("holster")
        cutscene:text("[voice:pete]* I was left to rot all by\nmyself...")
        cutscene:text("[voice:pete]* But little did they know,\nI was never alone.")
        cutscene:text("[voice:pete]* And I can tell you weren't\nalone out there either, Kris.")
        cutscene:text("[voice:pete]* We all got a friend inside of\nus.[wait:5]\n* And I'd like to meet yours.")
        -- (151.0) the box closes and he throws his head back laughing (his laugh, cut from the
        -- animation: 151.22-154.47, the cackle and the long "haaah" after it), still going as the camera pans away
        pete:setAnimation("laugh")
        cutscene:wait(0.22)
        Assets.playSound("petevb_laugh")
        cutscene:wait(0.28)

        ------------------------------------------------------------------
        -- 4. (151.5-154.0) The camera pans up off the set into white: it speeds up for
        --    0.75 s, then keeps going at 240 px/s until the room is gone.
        ------------------------------------------------------------------
        local white_above = Rectangle(-200, -1400, SCREEN_WIDTH + 400, 1400)
        white_above:setColor(1, 1, 1)
        Game.world:spawnObject(white_above, "below_ui")
        local cam = Game.world.camera
        cam.keep_in_bounds = false
        local cx, cy = cam.x, cam.y
        local pan_t = 0
        cutscene:wait(0.1)
        Game.world.timer:during(2.55, function()
            pan_t = pan_t + DT
            local moved
            if pan_t < 0.75 then moved = 0.5 * 320 * pan_t * pan_t
            else moved = 90 + (pan_t - 0.75) * 240 end
            cam.y = cy - moved
        end)
        cutscene:wait(3.1)

        -- Keep the box at the bottom like the video (Kris is off-screen now)
        cutscene:setTextboxTop(false)
        cutscene:text("[voice:pete]* Just smile to the camera,\nLightner.")
        cutscene:text("[voice:pete]* Or should I say...[wait:35]\nPartner.")
        cutscene:text("[voice:pete]* Let's re-imagine what this\nstudio couldn't.")
        cutscene:setTextboxTop(nil)

        ------------------------------------------------------------------
        -- 5. Lights... Camera... ACTION! (165.0-167.1). Each word pops up black and fades out
        --    over 0.4 s while the next party member fades in as a black silhouette. After
        --    "ACTION!" Susie swings her axe (still a silhouette) and the battle fades in.
        ------------------------------------------------------------------
        local white = overlay(1, 1, 1, 1, "above_events")
        -- Pete shouting it, and Susie's axe, as heard in the recording (r1 164.96-167.13)
        Assets.playSound("petevb_lightscameraaction")
        local sil = {
            silhouette("party/kris/dark/walk/right_1", 82, 89),
            silhouette("party/susie/dark/walk/right_1", 77, 169),
            silhouette("party/ralsei/dark/walk/right_1", 78, 260),
        }
        local caps = {
            caption("Lights", 251, 206, 48, { 0, 0, 0 }),
            caption("Camera", 215, 190, 72, { 0, 0, 0 }),
            caption("ACTION!", 151, 175, 100, { 0, 0, 0 }),
        }
        local gaps = { 0.467, 0.533, 0 }
        for i = 1, 3 do
            caps[i].alpha = 1
            Game.world.timer:tween(0.4, caps[i], { alpha = 0 }, "linear")
            Game.world.timer:tween(0.33, sil[i], { alpha = 1 }, "linear")
            if gaps[i] > 0 then cutscene:wait(gaps[i]) end
        end
        cutscene:wait(0.533)
        -- (166.40) all three silhouettes do their battle intros at once: Kris draws his sword,
        -- Susie swings her axe, Ralsei does his flourish (each once, at the battle intros' speed;
        -- positions from the walking sprites plus each intro's own offset)
        sil[1]:setSprite("party/kris/dark/battle/attack")
        sil[1]:setPosition(82 - 16, 89 - 12)
        sil[1]:play(1 / 15, false)
        sil[2]:setSprite("party/susie/dark/battle/attack")
        sil[2]:setPosition(15, 119)
        sil[2]:play(1 / 15, false)
        sil[3]:setSprite("party/ralsei/dark/battle/intro")
        sil[3]:setPosition(78 - 6, 260 - 4)
        sil[3]:play(1 / 15, false)
        cutscene:wait(0.6)

        Game:setFlag("petevb_intro_done", true)

        -- the battle fades in from white and its theme starts right then (167.13)
        Mod.pete_white_in = true
        -- (kept where the end of the battle can clear them on its last frame: see stageEnding)
        Game.world.pete_intro_overlays = { white, white_above, sil[1], sil[2], sil[3], caps[1], caps[2], caps[3] }
        cutscene:startEncounter("pete_vb", false)

        for _, o in ipairs({ white, white_above, sil[1], sil[2], sil[3], caps[1], caps[2], caps[3] }) do if not o:isRemoved() then o:remove() end end
        -- the fight is won: straight into the ending, still inside this cutscene
        if Game:getFlag("petevb_fight_done") and not Game:getFlag("petevb_ending_started") then
            Game:setFlag("petevb_ending_started", true)
            return cutscene:gotoCutscene("pete_ending", Game:getFlag("petevb_fight_route") and "fight" or "start")
        end
        cam.y = cy
        cam.keep_in_bounds = true
        cutscene:attachCamera()
        cutscene:attachFollowers()
    end,
}
