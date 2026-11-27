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
        cam:setPosition(SCREEN_WIDTH / 2, SCREEN_HEIGHT / 2)
        cutscene:setTextboxTop(false)

        local kris = cutscene:getCharacter("kris")
        local susie = cutscene:getCharacter("susie")
        local ralsei = cutscene:getCharacter("ralsei")
        local party = { kris, susie, ralsei }
        local pete = cutscene:getCharacter("pete")
        if not pete then
            local px, py = cutscene:getMarker("pete")
            pete = cutscene:spawnNPC("pete", px, py)
        end

        -- (216) Pete flat on the ground where he fell, the party still tied up in one bundle
        pete:setPosition(420, 282)
        pete.visible = true
        pete.alpha = 1
        pete:setAnimation("prone")
        for _, c in ipairs(party) do if c then c.visible = false end end
        local bundle = Sprite("party/bundle_6", 225, 280)
        bundle:setOrigin(0.5, 1)
        bundle:setScale(2)
        Game.world:spawnObject(bundle, "below_ui")
        cutscene:wait(2.0)

        -- (218) the rope comes loose
        Assets.playSound("whip_crack_only")
        local puff = Sprite("party/rope_1", 225, 230)
        puff:setOrigin(0.5, 0.5)
        puff:setScale(2)
        puff:setColor(0.6, 1, 1)
        Game.world:spawnObject(puff, "below_ui")
        puff:fadeOutAndRemove(0.6)
        cutscene:wait(0.4)
        bundle:remove()
        local spots = { { 139, 208 }, { 140, 300 }, { 137, 385 } }
        for i, c in ipairs(party) do
            if c then
                c:setPosition(spots[i][1], spots[i][2])
                c.visible = true
                c:setFacing("right")
            end
        end
        cutscene:wait(1.8)

        cutscene:text("* What am I even doing anymore.")
        cutscene:text("* I don't even know if what I'm\ndoing is right.")
        cutscene:text("* I just wanted to avenge my\ncreator.")
        cutscene:text("* But after all this,\nI wonder...")
        -- (238) he gets up; the ending song starts
        Game.world.music:play("pete_ending", 1, 1)
        pete:setAnimation("rise")
        cutscene:wait(0.4)
        pete:setAnimation("sad")
        cutscene:text("* Is this REALLY what he\nwould've wanted?")
        cutscene:text("* Ohh, Mr. Pete...\n* It's not too late to\nmake things right?", "concern", "ralsei")
        cutscene:text("* Save your breath, lil'\nfluff ball...")
        cutscene:text("* \"FATHER\" said the same thing,\nand look where it lead me...")
        cutscene:text("* ...")
        cutscene:text("* I think we should give him\nsome space...", "pensive", "ralsei")
        pete:setAnimation("wait")
        cutscene:text("* Wait...\n* If it isn't too much to ask...")
        cutscene:text("* Just one little favour...\n* And I won't bother y'all\nanymore.")
        cutscene:text("* If y'all happen to stumble\nupon my creator, then please,\nbring me to him...")
        pete:setAnimation("sorry")
        cutscene:text("* I'd like to see him again...\n* So I can personally tell him.\n* I'm sorry...")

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
        local card = EndCard()
        Game.world:spawnObject(card, "ui")
        cutscene:wait(6.5)
        card.page = 2
        cutscene:wait(3.0)
        cutscene:wait(function() return Input.pressed("confirm") end)
        Game.world.music:fade(0, 1)
        cutscene:wait(1.0)
        Game:setFlag("petevb_intro_done", true)
        Game:returnToMenu()
    end,
}
