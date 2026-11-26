function Mod:init()
    Mod.logger = Logger("Pete n VB", ConsoleFormats.GREEN)
    Mod.logger:info("Loaded " .. self.info.name .. "!")
end

function Mod:postInit(new_file)
    -- Play the intro the first time a save is started.
    if new_file or not Game:getFlag("petevb_intro_done", false) then
        Game.world:startCutscene("pete_intro", "start")
    end
end
