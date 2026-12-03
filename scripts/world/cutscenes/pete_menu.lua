-- The title menu (see PeteMenu): runs as a world cutscene so nobody can walk around behind it.
-- "Play the fight" goes on into the intro; "Attack practice" starts the battle with just the
-- chosen attack and comes back here when you stop.
return {
    ---@param cutscene WorldCutscene
    start = function(cutscene)
        -- (the party stays out of sight behind the menu)
        for _, id in ipairs({ "kris", "susie", "ralsei" }) do
            local c = cutscene:getCharacter(id)
            if c then c.visible = false end
        end
        while true do
            local menu = PeteMenu()
            Game.stage:addChild(menu)
            cutscene:wait(function() return menu.choice ~= nil and menu.alpha <= 0 end)
            local choice = menu.choice
            if choice.kind == "play" then
                menu:remove()
                if not Game:getFlag("petevb_intro_done", false) then
                    return cutscene:gotoCutscene("pete_intro", "start")
                end
                for _, id in ipairs({ "kris", "susie", "ralsei" }) do
                    local c = cutscene:getCharacter(id)
                    if c then c.visible = true end
                end
                return
            end
            if choice.kind == "weird" then
                menu:remove()
                return cutscene:gotoCutscene("weird_intro", "start")
            end
            -- attack practice
            PETE_PRACTICE = { wave = choice.wave, name = choice.name }
            menu:remove()
            cutscene:startEncounter("pete_vb", false)
            PETE_PRACTICE = nil
            if Game.world.music then Game.world.music:stop() end
        end
    end,
}
