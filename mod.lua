function Mod:init()
    Mod.logger = Logger("Pete n VB", ConsoleFormats.GREEN)
    Mod.logger:info("Loaded " .. self.info.name .. "!")
    -- Pete's attacks don't vanish when they hit you (the boot, the horse, the cowboys, the shots...):
    -- they keep going like in the video, and the usual invincibility frames stop repeat hits.
    Utils.hook(Bullet, "init", function(orig, bullet, ...)
        orig(bullet, ...)
        bullet.destroy_on_hit = false
    end)
end

--- Shared by the shield attacks: a shot that starts light blue at the screen edge in direction
--- `from` (radians, as seen from the SOUL) and flies at the point (cx, cy), turning red up close.
function PeteFireAt(wave, cx, cy, from, speed)
    local dx, dy = math.cos(from), math.sin(from)
    -- distance from (cx, cy) to the screen edge along that direction, plus a little
    local tx = dx > 0.01 and (SCREEN_WIDTH + 10 - cx) / dx or (dx < -0.01 and (-10 - cx) / dx or math.huge)
    local ty = dy > 0.01 and (SCREEN_HEIGHT - 150 + 10 - cy) / dy or (dy < -0.01 and (-10 - cy) / dy or math.huge)
    local d = math.min(tx, ty)
    return wave:spawnBullet("pete_shot", cx + dx * d, cy + dy * d, from + math.pi, speed or 16, "auto", true)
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
