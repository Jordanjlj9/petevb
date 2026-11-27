-- Battle background for the Pete n VB fight, matching the video:
--   0.0s  Pete's set (the graveyard stage) behind the battle
--   1.5s  the set fades to white and everyone turns into black silhouettes
--   7.9s  "Bullseye!" reel: an arrow hits the target, the target wobbles and fades
--   8.5s  the desert set for the rest of the fight
---@class PeteBattleBG : Object
local PeteBattleBG, super = Class(Object)

local T_WHITE = 1.5
local T_REEL = 7.9
local T_DESERT = 8.5

function PeteBattleBG:init()
    super.init(self, 0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
    self.layer = BATTLE_LAYERS["bottom"]
    self:setParallax(0, 0)
    self.t = 0
    self.fading_out = false
    self.set = Assets.getTexture("backgrounds/pete_set")
    self.desert = Assets.getTexture("backgrounds/desert_set")
    self.silhouette = 0

    -- The reel goes over everything, including the battle UI
    self.reel = Object(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
    self.reel.layer = 10000
    self.reel.draw = function() self:drawReel() end
end

function PeteBattleBG:onAdd(parent)
    super.onAdd(self, parent)
    parent:addChild(self.reel)
end

function PeteBattleBG:isFading() return self.fading_out end
function PeteBattleBG:fadeOut() self.fading_out = true end

function PeteBattleBG:setSilhouette(amount)
    self.silhouette = amount
    local c = 1 - amount
    local battlers = {}
    for _, b in ipairs(Game.battle.party) do table.insert(battlers, b) end
    for _, b in ipairs(Game.battle.enemies) do table.insert(battlers, b) end
    for _, b in ipairs(battlers) do
        b:setColor(c, c, c)
    end
end

function PeteBattleBG:update()
    super.update(self)
    local before = self.t
    self.t = self.t + DT
    -- If the player picks their actions before the reel plays, play it right away so the
    -- first turn's talking happens on the desert set like in the video.
    local menu_states = { INTRO = true, ACTIONSELECT = true, MENUSELECT = true, ENEMYSELECT = true, PARTYSELECT = true }
    if self.t < T_REEL and not menu_states[Game.battle.state] then
        self.t = T_REEL
    end

    if self.t >= T_WHITE and self.t < T_REEL then
        self:setSilhouette(math.min(1, (self.t - T_WHITE) / 0.4))
    elseif before < T_DESERT and self.t >= T_DESERT then
        self:setSilhouette(0)
    end
    if before < T_REEL and self.t >= T_REEL then
        Assets.playSound("bigcut")
    end
end

function PeteBattleBG:draw()
    local t = self.t
    if t < T_WHITE then
        Draw.setColor(1, 1, 1, 1)
        Draw.draw(self.set, 0, 0)
    elseif t < T_DESERT then
        local fade = math.min(1, (t - T_WHITE) / 0.4)
        Draw.setColor(1, 1, 1, 1)
        Draw.draw(self.set, 0, 0)
        Draw.setColor(1, 1, 1, fade)
        love.graphics.rectangle("fill", 0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
    else
        Draw.setColor(1, 1, 1, 1)
        Draw.draw(self.desert, 0, 0, 0, 2, 2)
    end
    Draw.setColor(1, 1, 1, 1)
    super.draw(self)
end

function PeteBattleBG:drawReel()
    local t = self.t
    if t < T_REEL or t > T_DESERT + 0.3 then return end
    local frame
    local alpha = 1
    if t < T_REEL + 0.08 then
        frame = 1
    elseif t < T_REEL + 0.3 then
        frame = 2
    else
        frame = 3 + math.min(6, math.floor((t - T_REEL - 0.3) / 0.05))
        alpha = 1 - math.max(0, (t - T_DESERT) / 0.3)
    end
    local tex = Assets.getTexture("backgrounds/reel/reel_" .. frame)
    Draw.setColor(1, 1, 1, alpha)
    Draw.draw(tex, 0, 0, 0, 2, 2)
    Draw.setColor(1, 1, 1, 1)
end

return PeteBattleBG
