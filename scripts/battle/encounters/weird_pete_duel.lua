-- Weird route: "Let the ashes flow from our grand duel!" (video 297-305.6). The battle starts on
-- the stage ("* Bullseye!", FRIEND INSIDE ME), and three seconds in everything goes white, just
-- the two of them in black, facing off; then Pete calls it off and it's back to the stage.
-- You can pick an action, but there isn't time for it to happen.
local Duel, super = Class(Encounter)

function Duel:init()
    super.init(self)
    self.text = "* Bullseye!"
    self.music = "pete_battle"
    self.background = false
    -- (video: Pete at native 180-259 x 82-149 on the right)
    self.pete = self:addEnemy("pete_duel", 452, 298)
end

function Duel:getPartyPosition(index)
    -- (video: Kris at native 62-80 x 117-155)
    return 142, 310
end

function Duel:onBattleInit()
    local bg = Sprite("weird/hall/stage_wrecked", 0, 0)
    bg:setScale(2)
    bg.layer = BATTLE_LAYERS["bottom"]
    Game.battle:addChild(bg)
    self.bg = bg
end

function Duel:onBattleStart()
    local battle = Game.battle
    -- (300.1) white, the two of them in black
    battle.timer:after(3.1, function()
        local white = Rectangle(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
        white:setColor(1, 1, 1)
        white.layer = BATTLE_LAYERS["bottom"] + 1
        battle:addChild(white)
        for _, b in ipairs(battle.party) do b:setColor(0, 0, 0) end
        if self.pete.look then self.pete.look:setColor(0, 0, 0) end
    end)
    -- (304.4) the music stops; (305.6) back to the stage
    battle.timer:after(7.4, function() if battle.music then battle.music:stop() end end)
    battle.timer:after(8.6, function() battle:returnToWorld() end)
end

-- (no attack: it's called off before anything happens)
function Duel:getNextWaves() return {} end

return Duel
