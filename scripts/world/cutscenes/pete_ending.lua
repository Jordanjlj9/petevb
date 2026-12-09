-- The ending after the fight (part 4, 216-333): back on Pete's set. The party is still tied up
-- in the lasso, Pete lies where he fell. The rope comes loose, Pete gets up and talks, asks one
-- favour and leaves; the party gets his voicebox and a ShadowCrystal. Then on a black screen
-- Susie says goodbye to her hero, and the credits (PeteCredits). The ending song starts after
-- "I wonder..." and plays once, like in the video; the credits have their own music.
return {
    start = function(cutscene)
        -- let the battle finish returning to the world first (it re-shows the party)
        cutscene:wait(1 / 30)
        local cam = Game.world.camera
        cam.keep_in_bounds = true
        if not Game.world.pete_bundle then cam:setPosition(SCREEN_WIDTH / 2, SCREEN_HEIGHT / 2) end
        cutscene:setTextboxTop(false)

        local kris = cutscene:getCharacter("kris")
        local susie = cutscene:getCharacter("susie")
        local ralsei = cutscene:getCharacter("ralsei")
        local party = { kris, susie, ralsei }
        -- Susie and Ralsei stand where we put them (not trailing behind Kris)
        cutscene:detachFollowers()
        local pete = cutscene:getCharacter("pete")
        if not pete then
            local px, py = cutscene:getMarker("pete")
            pete = cutscene:spawnNPC("pete", px, py)
        end

        -- (215.77) Pete flat on the ground where he fell, the party still tied up in one bundle
        -- (the battle already set this up on its last frame; this covers any other way in)
        local bundle = Game.world.pete_bundle
        if not bundle then
            pete:setPosition(420, 282)
            pete.visible = true
            pete.alpha = 1
            pete:setAnimation("prone")
            for _, c in ipairs(party) do if c then c.visible = false end end
            bundle = Sprite("party/bundle", 225, 280)
            bundle:setOrigin(0.5, 1)
            bundle:setScale(2)
            bundle:play(1 / 6, true)
            Game.world:spawnObject(bundle, "below_ui")
            Game.world.pete_ending_at = RUNTIME
        end
        Game.world.pete_bundle = nil
        local t0 = Game.world.pete_ending_at or RUNTIME
        local function waitUntil(t)
            local left = t - (RUNTIME - t0)
            if left > 0 then cutscene:wait(left) end
        end
        -- (218.09, 218.59) the bundle wriggles: two bumps, each one jolting it from side to side
        local bx = bundle.x
        local function jolt()
            Assets.playSound("bump")
            local steps = { -7, 4, -1, -1, 1, 0 }
            for i, dx in ipairs(steps) do
                Game.world.timer:after((i - 1) / 30, function()
                    if not bundle:isRemoved() then bundle.x = bx + dx end
                end)
            end
        end
        waitUntil(2.357)
        jolt()
        waitUntil(2.857)
        jolt()

        -- (219.08) Susie bursts out of the top of it with her axe: one swing (her Rude Buster
        -- move, without the spell) splits the coil down the middle. Kris and Ralsei are standing
        -- inside it, facing us.
        waitUntil(3.35)
        bundle:remove()
        Assets.playSound("petevb_ropecut")
        local free = { kris = { 186, 262 }, susie = { 221, 272 }, ralsei = { 254, 262 } }
        for _, c in ipairs(party) do
            if c then
                local at = free[c.actor.id] or { c.x, c.y }
                c:setPosition(at[1], at[2])
                c.visible = true
                c:setFacing("down")
            end
        end
        -- (the swing and the landing: her Rude Buster frames from the leap on, 219.08-219.75,
        -- then she stays crouched until they move off)
        if susie then
            susie:setSprite("battle/rudebuster")
            susie.sprite:setAnimation({ "battle/rudebuster", 1 / 15, false, frames = { 7, 7, 8, 9, 10, 11, 12, 13, 14, 15 } })
        end
        local split = Sprite("party/rope_1", 230, 277)
        split:setOrigin(0.5, 1)
        split:setScale(2)
        Game.world:spawnObject(split, "below_ui")
        -- (219.25) the two halves jump apart, up and out, go grey and fade (gone by 220.1)
        waitUntil(3.52)
        split:remove()
        for _, h in ipairs({ { "party/rope_2", 182, 265, -1 }, { "party/rope_3", 264, 262, 1 } }) do
            local r = Sprite(h[1], h[2], h[3])
            r:setOrigin(0.5, 1)
            r:setScale(2)
            Game.world:spawnObject(r, "below_ui")
            -- (left half: out 22 px then drifting another 60; right half: 34 then 52)
            local out1, out2 = (h[4] < 0) and 22 or 34, (h[4] < 0) and 60 or 52
            local x1 = h[2] + h[4] * out1
            r:slideTo(x1, 212, 0.15, "out-quad", function()
                r:slideTo(x1 + h[4] * out2, 218, 0.7, "linear")
            end)
            Game.world.timer:after(0.2, function()
                r:setColor(0.7, 0.7, 0.7)
                Game.world.timer:tween(0.55, r, { alpha = 0 }, "linear", function() r:remove() end)
            end)
        end
        waitUntil(4.4)

        -- (220.13) they go and stand over on the left, in a line
        if susie then susie:resetSprite() end
        local spots = { { 139, 208 }, { 140, 300 }, { 137, 385 } }
        for i, c in ipairs(party) do
            if c then cutscene:walkTo(c, spots[i][1], spots[i][2], 0.6, "right") end
        end
        cutscene:wait(0.7)
        -- (the walk can get caught on the set's walls: make sure everyone ends up in place)
        for i, c in ipairs(party) do
            if c then
                c.physics.move_target = nil
                c:setPosition(spots[i][1], spots[i][2])
                c:setFacing("right")
            end
        end
        cutscene:wait(2.4)

        cutscene:text("[voice:pete]* What am I even doing anymore.")
        cutscene:text("[voice:pete]* I don't even know if what I'm\ndoing is right.")
        cutscene:text("[voice:pete]* I just wanted to avenge my\ncreator.")
        cutscene:text("[voice:pete]* But after all this,\nI wonder...")
        -- (full video 796.83) the box closes and he gets up at once; (797.69) the ending song
        -- starts and (797.79) he goes on, in his usual voice
        pete:setAnimation("prone_up")
        cutscene:wait(0.4)
        pete:setAnimation("sad")
        cutscene:wait(0.46)
        Game.world.music:play("pete_ending", 1, 1)
        -- it plays once and stops, like the video (it isn't a loop)
        Game.world.music:setLooping(false)
        cutscene:wait(0.1)
        cutscene:text("[voice:pete]* Is this REALLY what he\nwould've wanted?")
        cutscene:text("* Ohh, Mr. Pete...\n* It's not too late to\nmake things right?", "concern", "ralsei")
        cutscene:text("[voice:pete]* Save your breath, lil'\nfluff ball...")
        cutscene:text("[voice:pete]* \"FATHER\" said the same thing,\nand look where it lead me...")
        cutscene:text("[voice:pete]* ...")
        cutscene:text("* I think we should give him\nsome space...", "pensive", "ralsei")
        cutscene:text("[voice:pete]* Wait...\n* If it isn't too much to ask...")
        -- (265) a finger up
        pete:setAnimation("wait")
        cutscene:wait(0.5)
        cutscene:text("[voice:pete]* Just one little favour...\n* And I won't bother y'all\nanymore.")
        cutscene:text("[voice:pete]* If y'all happen to stumble\nupon my creator, then please,\nbring me to him...")
        cutscene:text("[voice:pete]* I'd like to see him again...\n* So I can personally tell him.\n* I'm sorry...")
        pete:setAnimation("sorry")
        cutscene:wait(0.8)

        -- he leaves
        pete:fadeTo(0, 1.0)
        cutscene:wait(1.6)
        pete:remove()

        Assets.playSound("item")
        Game.inventory:addItem("cartoon_voicebox")
        cutscene:text("* (You got CartoonVoicebox.)")
        Assets.playSound("item")
        Game.inventory:addItem("shadowcrystal")
        cutscene:text("* (You got ShadowCrystal.)")

        -- (304) fade to black; Susie, to nobody in particular
        local black = Rectangle(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
        black:setColor(0, 0, 0)
        black:setParallax(0, 0)
        black.alpha = 0
        Game.world:spawnObject(black, "below_textbox")
        Game.world.timer:tween(1.0, black, { alpha = 1 })
        cutscene:wait(1.5)
        cutscene:text("* I'll make sure to fulfill\nthat favour, Pete...", "sincere", "susie")
        cutscene:text("* You'll always be my hero...", "sad", "susie")
        cutscene:text("* Did you say something.", "small_smile", "ralsei")
        cutscene:text("* MIND YOUR OWN DAMN\nBUSINESS!!", "teeth", "susie")
        cutscene:text("* ...", "annoyed_down", "susie")
        cutscene:text("* Ride high, vigilante!\n* Ride high.", "sincere_smile", "susie")

        -- the credits (from the credits recording): their own music, which starts as she finishes
        -- that line (1.88 s before the box closes), then the logo, the names, the room with the
        -- poster, "The End", the SOUL in the theatre, "The End?" and the bird backstage
        Game.world.music:play("pete_credits", 1, 1)
        Game.world.music:setLooping(false)
        Game.world.music:seek(1.88)
        local credits = PeteCredits()
        Game.world:spawnObject(credits, "top")
        cutscene:wait(function() return credits:isDone() end)
        cutscene:wait(function() return Input.pressed("confirm") end)
        Game.world.music:fade(0, 1)
        Game.world.timer:tween(1.0, credits, { fade = 1 })
        cutscene:wait(1.0)
        Game:setFlag("petevb_intro_done", true)
        Game:returnToMenu()
    end,

    -- FIGHT route ending (new: the animation only has the route where they talk him down). They
    -- knocked him out of the fight before his Grand Finale: he stays down where he fell, owns up,
    -- and lets them take the ShadowCrystal. They leave him there; no song, no credits.
    fight = function(cutscene)
        cutscene:wait(1 / 30)
        local cam = Game.world.camera
        cam.keep_in_bounds = true
        cam:setPosition(SCREEN_WIDTH / 2, SCREEN_HEIGHT / 2)
        cutscene:setTextboxTop(false)
        cutscene:detachFollowers()
        local pete = cutscene:getCharacter("pete")
        if not pete then
            local px, py = cutscene:getMarker("pete")
            pete = cutscene:spawnNPC("pete", px, py)
        end
        if not Game.world.pete_ending_at then
            -- (any other way in: put him down where the fall leaves him)
            pete:setPosition(420, 282)
            pete.visible = true
            pete:setAnimation("prone")
        end
        -- the three of them where they stood in the battle, facing him (again here, once the
        -- followers are let go, so none of them is still trailing after Kris)
        local spots = { kris = { 186, 262 }, susie = { 221, 272 }, ralsei = { 254, 262 } }
        for id, at in pairs(spots) do
            local c = cutscene:getCharacter(id)
            if c then
                c:setPosition(at[1], at[2])
                c.visible = true
                c.alpha = 1
                c:resetSprite()
                c:setFacing("right")
            end
        end
        Game.world.pete_ending_at = nil
        cutscene:wait(1.6)

        cutscene:text("* ...", "annoyed_down", "susie")
        cutscene:text("* Mr. Pete...?", "concern", "ralsei")
        cutscene:text("[voice:pete]* ...Heh.")
        cutscene:text("[voice:pete]* Beaten by a buncha kids, on\nmy own stage.")
        cutscene:text("[voice:pete]* Some vigilante I turned out\nto be.")
        cutscene:text("* Dude, YOU started it!", "annoyed", "susie")
        cutscene:text("[voice:pete]* ...Yeah.[wait:10] I reckon I did.")
        cutscene:text("[voice:pete]* Go on.[wait:5] Take what you came\nfor and git.")

        -- (the crystal rolls out from under his hat)
        Assets.playSound("item")
        Game.inventory:addItem("shadowcrystal")
        cutscene:text("* (You got ShadowCrystal.)")
        cutscene:text("* We should go, Kris.", "pensive", "ralsei")
        cutscene:text("* ...Yeah.", "annoyed_down", "susie")

        -- they walk off to the left and leave him lying there
        for i, id in ipairs({ "kris", "susie", "ralsei" }) do
            local c = cutscene:getCharacter(id)
            if c then cutscene:walkTo(c, -60 - (i - 1) * 30, c.y, 2.4, "left") end
        end
        cutscene:wait(2.8)
        cutscene:text("[voice:pete]* ...")
        cutscene:text("[voice:pete]* Sorry, FATHER.")

        -- black, then the end card
        local card = Object(0, 0)
        card:setParallax(0, 0)
        card.layer = WORLD_LAYERS["top"]
        card.alpha = 0
        local big, small = Assets.getFont("main_mono", 32), Assets.getFont("main_mono", 16)
        card.draw = function(o)
            Draw.setColor(0, 0, 0, o.alpha)
            love.graphics.rectangle("fill", 0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
            local k = math.max(0, o.alpha * 2 - 1)
            Draw.setColor(1, 1, 1, k)
            love.graphics.setFont(big)
            love.graphics.printf("THE END", 0, 206, SCREEN_WIDTH, "center")
            Draw.setColor(0.55, 0.55, 0.55, k)
            love.graphics.setFont(small)
            love.graphics.printf("FIGHT ROUTE", 0, 252, SCREEN_WIDTH, "center")
            Draw.setColor(1, 1, 1, 1)
        end
        Game.world:addChild(card)
        Game.world.timer:tween(2.0, card, { alpha = 1 })
        cutscene:wait(2.5)
        cutscene:wait(function() return Input.pressed("confirm") end)
        Game:setFlag("petevb_intro_done", true)
        Game:returnToMenu()
    end,
    -- PACIFY route ending: the same scene, but he's fast asleep where he fell.
    pacify = function(cutscene)
        cutscene:wait(1 / 30)
        local cam = Game.world.camera
        cam.keep_in_bounds = true
        cam:setPosition(SCREEN_WIDTH / 2, SCREEN_HEIGHT / 2)
        cutscene:setTextboxTop(false)
        cutscene:detachFollowers()
        local pete = cutscene:getCharacter("pete")
        if not pete then
            local px, py = cutscene:getMarker("pete")
            pete = cutscene:spawnNPC("pete", px, py)
        end
        if not Game.world.pete_ending_at then
            -- (any other way in: put him down where the fall leaves him)
            pete:setPosition(420, 282)
            pete.visible = true
            pete:setAnimation("prone")
        end
        -- the three of them where they stood in the battle, facing him (again here, once the
        -- followers are let go, so none of them is still trailing after Kris)
        local spots = { kris = { 186, 262 }, susie = { 221, 272 }, ralsei = { 254, 262 } }
        for id, at in pairs(spots) do
            local c = cutscene:getCharacter(id)
            if c then
                c:setPosition(at[1], at[2])
                c.visible = true
                c.alpha = 1
                c:resetSprite()
                c:setFacing("right")
            end
        end
        Game.world.pete_ending_at = nil
        cutscene:wait(1.6)

        cutscene:text("[voice:pete]* Zzz...")
        cutscene:text("* Is he... snoring?", "annoyed_down", "susie")
        cutscene:text("* Shh! Let him rest, Susie.", "smile", "ralsei")
        cutscene:text("[voice:pete]* ...mmh...[wait:10] five more minutes,\nFATHER...")
        cutscene:text("* ...", "pensive", "ralsei")
        cutscene:text("* C'mon. Grab the thing before\nhe wakes up.", "annoyed", "susie")

        -- (the crystal rolls out from under his hat)
        Assets.playSound("item")
        Game.inventory:addItem("shadowcrystal")
        cutscene:text("* (You got ShadowCrystal.)")
        cutscene:text("* We should go, Kris.", "pensive", "ralsei")
        cutscene:text("* ...Yeah.", "annoyed_down", "susie")

        -- they walk off to the left and leave him lying there
        for i, id in ipairs({ "kris", "susie", "ralsei" }) do
            local c = cutscene:getCharacter(id)
            if c then cutscene:walkTo(c, -60 - (i - 1) * 30, c.y, 2.4, "left") end
        end
        cutscene:wait(2.8)
        cutscene:text("[voice:pete]* ...")
        cutscene:text("[voice:pete]* Zzz...")

        -- black, then the end card
        local card = Object(0, 0)
        card:setParallax(0, 0)
        card.layer = WORLD_LAYERS["top"]
        card.alpha = 0
        local big, small = Assets.getFont("main_mono", 32), Assets.getFont("main_mono", 16)
        card.draw = function(o)
            Draw.setColor(0, 0, 0, o.alpha)
            love.graphics.rectangle("fill", 0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
            local k = math.max(0, o.alpha * 2 - 1)
            Draw.setColor(1, 1, 1, k)
            love.graphics.setFont(big)
            love.graphics.printf("THE END", 0, 206, SCREEN_WIDTH, "center")
            Draw.setColor(0.55, 0.55, 0.55, k)
            love.graphics.setFont(small)
            love.graphics.printf("PACIFY ROUTE", 0, 252, SCREEN_WIDTH, "center")
            Draw.setColor(1, 1, 1, 1)
        end
        Game.world:addChild(card)
        Game.world.timer:tween(2.0, card, { alpha = 1 })
        cutscene:wait(2.5)
        cutscene:wait(function() return Input.pressed("confirm") end)
        Game:setFlag("petevb_intro_done", true)
        Game:returnToMenu()
    end,
}
