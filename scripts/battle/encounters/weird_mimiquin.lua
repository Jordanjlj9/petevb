-- Weird route, battle 1 (video "Friends Till The End" 50.9-104): Kris alone against Mimiquin on
-- Tenna's stage, Toriel standing off to the left ("Toriel refuses to fight."). Rebuilt from the
-- video: the stage is the video's own frame, the sprites are cut from it.
--   Turn 1  Check / "Hold still." -> it turns into a copy of Kris and slashes (150 -> ~121)
--   Turn 2  "Mimiquin mocks the way you stand." / "I'll make you eat those words." -> it turns
--           back and its broken white heart hunts the SOUL down (-> ~4 HP)
--   Turn 3  "Is it smoking in here or is it just me?" -> Help ("Kris begged for help")
-- Nothing here can kill Kris: everything stops at 1 HP. Help only works at 50 HP or less (its
-- description counts down how much more there is to lose).
local Mimi, super = Class(Encounter)

function Mimi:init()
    super.init(self)
    self.text = "* Toriel refuses to fight."
    -- (the real song once its file is in: Berdly Battle, Snowgrave Route)
    self.music = weirdSong("mimiquin")
    self.background = false
    self.mimi = self:addEnemy("mimiquin", 452, 286)
    self.mimi_home_x = 452
    self.helped = false
end

function Mimi:getPartyPosition(index)
    -- (video: Kris at native 78-109 x 101-136)
    return 188, 276
end

function Mimi:onBattleInit()
    -- the stage behind everything, and Toriel on the left (video native 48,110)
    local bg = Sprite("weird/hall/stage", 0, 0)
    bg:setScale(2)
    bg.layer = BATTLE_LAYERS["bottom"]
    Game.battle:addChild(bg)
    local toriel = Sprite("weird/hall/toriel_battle", 96, 220)
    toriel:setScale(2)
    toriel.layer = BATTLE_LAYERS["below_battlers"]
    Game.battle:addChild(toriel)
    self.toriel = toriel
end

function Mimi:getEncounterText()
    local turn = Game.battle.turn_count
    if turn == 2 then return "* Mimiquin mocks the way you stand." end
    if turn >= 3 then return "* Is it smoking in here or is it just me?" end
    return self.text
end

function Mimi:getNextWaves()
    local turn = Game.battle.turn_count
    if turn % 2 == 1 then return { "mimi_slash" } end
    return { "mimi_heart" }
end

function Mimi:getDialogueCutscene()
    local turn = Game.battle.turn_count
    local mimi = self.mimi
    return function(cutscene)
        if turn % 2 == 1 then
            cutscene:battlerText(mimi, "[voice:default]Hold still.")
        else
            cutscene:battlerText(mimi, "[voice:default]I'll make you eat\nthose words.")
        end
    end
end

--- After Help goes through: a hard cut to black and straight back to the world (the cutscene
--- picks up from there at video time 103.6).
function Mimi:cutToBlack()
    local black = Rectangle(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
    black:setColor(0, 0, 0)
    black.layer = 100000
    Game.battle:addChild(black)
    if Game.battle.music then Game.battle.music:stop() end
    Game.battle.timer:after(1 / 30, function() Game.battle:returnToWorld() end)
end

function Mimi:onActionsEnd()
    return self.helped
end

return Mimi
