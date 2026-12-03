-- Battle background for the Pete n VB fight, matching the video:
--   0.0s  Pete's set (the graveyard stage) behind the battle
--   1.5s  the set fades to white and everyone turns into black silhouettes
--   9.5s  "Bullseye!" reel: an arrow hits the target, the target wobbles and fades
--   9.83s the desert set for the rest of the fight
---@class PeteBattleBG : Object
local PeteBattleBG, super = Class(Object)

local T_WHITE = 1.5
-- (full video: the battle appears at 167.125; a white flash at 176.58, the black "Bullseye!" reel
-- 176.625-176.958, then the desert) — the reel was coming 1.6 s too soon
local T_REEL = 9.5
local T_DESERT = 9.83
local SKY_START = 13.4
local SKY_STEP = 6

function PeteBattleBG:init()
    super.init(self, 0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
    self.layer = BATTLE_LAYERS["bottom"]
    self:setParallax(0, 0)
    self.t = 0
    self.fading_out = false
    self.set = Assets.getTexture("backgrounds/pete_set")
    self.desert = Assets.getTexture("backgrounds/desert_set")
    -- the cloudy sky behind the desert set (measured from all four recordings at 30 fps): it holds
    -- still when the desert first shows up and starts drifting left at 11.8 s, ~102 px/s at 1x, in
    -- choppy 6-px steps (the animation's own frame rate, about 17.8 a second), one full loop every
    -- ~4.83 s with a short hitch where it wraps round. It only runs while it's your turn: it stops
    -- dead the moment the background goes dark for one of Pete's attack lines and stays put
    -- through the whole attack (r2 27.17-37.43, 66.6-79.17, 94.2-107.27...), then carries on from
    -- the same spot as the box spins away. It also stops while the cylinder is up, and for good
    -- once the Grand Finale is over. The little flag on the rocks waves (frames 5-11 at 12 fps).
    self.sky = Assets.getTexture("backgrounds/sky")
    self.sky_x = 434
    self.sky_paused = false
    self.sky_stopped = false
    self.flag = {}
    for i = 1, 11 do self.flag[i] = Assets.getTexture("backgrounds/flag_" .. i) end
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

--- Pete's attack turns (from his dark line to the end of the attack) hold the sky still.
function PeteBattleBG:skyHeld()
    local battle = Game.battle
    if not battle then return false end
    if battle.encounter and battle.encounter.dark_line then return true end
    return battle.state == "DEFENDINGBEGIN" or battle.state == "DEFENDING"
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
    if self.t >= SKY_START and not self.sky_paused and not self.sky_stopped and not self:skyHeld() then
        self.sky_x = (self.sky_x + 102.5 * DT) % self.sky:getWidth()
    end
    -- The "Bullseye!" target is always hit at the same moment (9.5 s), like the recording,
    -- no matter how fast the first turn's actions are picked.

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
        local w = self.sky:getWidth()
        local x = -math.floor(self.sky_x / SKY_STEP) * SKY_STEP * 2
        while x < SCREEN_WIDTH do
            Draw.draw(self.sky, x, -40, 0, 2, 2)
            x = x + w * 2
        end
        Draw.draw(self.desert, 0, 0, 0, 2, 2)
        local f = 5 + math.floor(self.t * 12) % 7
        Draw.draw(self.flag[f], 373, 44, 0, 2, 2)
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
