function Mod:init()
    Mod.logger = Logger("Pete n VB", ConsoleFormats.GREEN)
    Mod.logger:info("Loaded " .. self.info.name .. "!")
end

-- HP the party has in the video (KRIS 150, SUSIE 170, RALSEI 130)
local PARTY_HP = { kris = 150, susie = 170, ralsei = 130 }

function Mod:postInit(new_file)
    if new_file then
        for id, hp in pairs(PARTY_HP) do
            local chara = Game:getPartyMember(id)
            if chara then
                chara.stats.health = hp
                chara.health = hp
            end
        end
    end
    -- Play the intro the first time a save is started.
    if new_file or not Game:getFlag("petevb_intro_done", false) then
        Game.world:startCutscene("pete_intro", "start")
    end
end
