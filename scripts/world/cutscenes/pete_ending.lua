-- The ending after the fight (part 4, 216-333): back on Pete's set. The party is still tied up
-- in the lasso, Pete lies where he fell. The rope comes loose, Pete gets up and talks, asks one
-- favour and leaves; the party gets his voicebox and a ShadowCrystal. Then on a black screen
-- Susie says goodbye to her hero, and the end card. The ending song ("That's All Folks" by
-- Cyndi) starts after "I wonder..." like in the video.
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
            bundle = Sprite("party/bundle_6", 225, 280)
            bundle:setOrigin(0.5, 1)
            bundle:setScale(2)
            Game.world:spawnObject(bundle, "below_ui")
            Game.world.pete_ending_at = love.timer.getTime()
        end
        Game.world.pete_bundle = nil
        -- (219.0, 3.23 s after the cut) Susie cuts them free
        local since = love.timer.getTime() - (Game.world.pete_ending_at or love.timer.getTime())
        cutscene:wait(math.max(0.1, 3.23 - since))

        -- (219.0) Susie hacks through the rope with her axe: the coil splits in two and the
        -- halves fly off and fade (219.2-220.1); everyone's standing where the bundle was
        bundle:remove()
        local free = { { 188, 278 }, { 230, 282 }, { 270, 278 } }
        for i, c in ipairs(party) do
            if c then
                c:setPosition(free[i][1], free[i][2])
                c.visible = true
                c:setFacing("right")
            end
        end
        -- the rope's still round them until it's cut
        local coil = Sprite("party/coil", 225, 280)
        coil:setOrigin(0.5, 1)
        coil:setScale(2)
        Game.world:spawnObject(coil, "below_ui")
        -- Susie's Rude Buster: the swing, then the beam bursts the rope apart
        if susie then susie:setAnimation("battle/rude_buster") end
        cutscene:wait(15 / 30)
        Assets.playSound("rudebuster_swing")
        local sx, sy = 196, 200
        if susie then sx, sy = susie.x + 14, susie.y - 30 end
        local cut = false
        local function burstRope()
            if cut then return end
            cut = true
            coil:remove()
            Assets.playSound("scytheburst")
            for _, h in ipairs({ { "party/rope_2", 207, -1 }, { "party/rope_3", 247, 1 } }) do
                local r = Sprite(h[1], h[2], 262)
                r:setOrigin(0.5, 1)
                r:setScale(2)
                Game.world:spawnObject(r, "below_ui")
                r:slideTo(h[2] + h[3] * 80, 205, 0.5, "out-quad")
                Game.world.timer:after(0.45, function()
                    r:setColor(0.75, 0.75, 0.75)
                    Game.world.timer:tween(0.5, r, { alpha = 0 }, "linear", function() r:remove() end)
                end)
            end
        end
        local beam = RudeBusterBeam(false, sx, sy, 225, 248, function() burstRope() end)
        Game.world:spawnObject(beam, "below_ui")
        -- (in case the beam's hit never fires, e.g. a very slow frame)
        Game.world.timer:after(0.6, burstRope)
        cutscene:wait(1.4)

        -- (220.4) they go and stand over on the left, in a line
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

        cutscene:text("* What am I even doing anymore.")
        cutscene:text("* I don't even know if what I'm\ndoing is right.")
        cutscene:text("* I just wanted to avenge my\ncreator.")
        cutscene:text("* But after all this,\nI wonder...")
        -- (238) he gets up; the ending song starts
        Game.world.music:play("pete_ending", 1, 1)
        -- it plays once and stops, like the video (it isn't a loop)
        Game.world.music:setLooping(false)
        pete:setAnimation("rise")
        cutscene:wait(0.4)
        pete:setAnimation("sad")
        -- (this one line has a different voice in the recording: DELTARUNE's Toriel blip, r4 240.69)
        cutscene:text("[voice:toriel]* Is this REALLY what he\nwould've wanted?")
        cutscene:text("* Ohh, Mr. Pete...\n* It's not too late to\nmake things right?", "concern", "ralsei")
        cutscene:text("* Save your breath, lil'\nfluff ball...")
        cutscene:text("* \"FATHER\" said the same thing,\nand look where it lead me...")
        cutscene:text("* ...")
        cutscene:text("* I think we should give him\nsome space...", "pensive", "ralsei")
        cutscene:text("* Wait...\n* If it isn't too much to ask...")
        -- (265) a finger up
        pete:setAnimation("wait")
        cutscene:wait(0.5)
        cutscene:text("* Just one little favour...\n* And I won't bother y'all\nanymore.")
        cutscene:text("* If y'all happen to stumble\nupon my creator, then please,\nbring me to him...")
        cutscene:text("* I'd like to see him again...\n* So I can personally tell him.\n* I'm sorry...")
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

        -- end card, then the credits
        -- (323) the logo; (326) "Chapter 3 Secret boss (Fan Take)" under it; (330) the credits
        cutscene:wait(1.0)
        local card = EndCard()
        Game.world:spawnObject(card, "top")
        cutscene:wait(3.0)
        card.subtitle = true
        cutscene:wait(4.0)
        card.page = 2
        cutscene:wait(3.0)
        cutscene:wait(function() return Input.pressed("confirm") end)
        Game.world.music:fade(0, 1)
        cutscene:wait(1.0)
        Game:setFlag("petevb_intro_done", true)
        Game:returnToMenu()
    end,
}
