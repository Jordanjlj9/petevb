-- The background darkener for this fight, matching the recordings instead of Kristal's default:
--  * the background only goes dark from Pete's "dark" line (the one before each attack), not from
--    the start of the enemy dialogue; it reaches ~94% black (white -> 15) in about 0.4 s
--  * during the attack itself the party fades out completely (~0.4 s) and pops back in ~0.2 s
--    when it ends; the background then lightens again over ~0.9 s
--  * the party is never greyed out while he talks
---@class PeteDarkener : BattleDarkener
local PeteDarkener, super = Class(BattleDarkener)

local MAX_DARK = 0.94

function PeteDarkener:init()
    super.init(self)
    self.amount = 0
    self.party_fade = 1
end

function PeteDarkener:undarken()
    super.undarken(self)
    local enc = Game.battle and Game.battle.encounter
    if enc then enc.dark_line = false end
end

-- (Battle:darken() does nothing while an old darkener is still fading out, so this re-arms itself.)
function PeteDarkener:wantsDark()
    local battle = Game.battle
    -- the Grand Finale handles its own darkness (the battle stays light until the lasso throw)
    for _, w in ipairs(battle.waves or {}) do
        if w.no_darken then return false end
    end
    if battle.state == "DEFENDINGBEGIN" or battle.state == "DEFENDING" or battle.encounter.dark_line then
        self.darken = true
        return true
    end
    return false
end

function PeteDarkener:update()
    Object.update(self)
    local battle = Game.battle

    if self:wantsDark() then
        self.amount = math.min(1, self.amount + DT / 0.4)
    else
        self.amount = math.max(0, self.amount - DT / 0.9)
    end

    local hide = self.darken and battle.state == "DEFENDING"
    local before = self.party_fade
    if hide then
        self.party_fade = math.max(0, self.party_fade - DT / 0.4)
    else
        self.party_fade = math.min(1, self.party_fade + DT / 0.2)
    end
    -- only touch the party while fading, so cutscenes can still hide/show them freely
    if self.party_fade ~= before or self.party_fade < 1 then
        for _, b in ipairs(battle.party) do b.alpha = self.party_fade end
    end

    if not self.darken and self.amount <= 0 and self.party_fade >= 1 then
        self:remove()
        battle.darkener = nil
    end
end

function PeteDarkener:draw()
    Object.draw(self)
    love.graphics.setColor(0, 0, 0, self.amount * MAX_DARK)
    love.graphics.rectangle("fill", -40, -40, SCREEN_WIDTH + 80, SCREEN_HEIGHT + 80)
    love.graphics.setColor(1, 1, 1, 1)
end

return PeteDarkener
