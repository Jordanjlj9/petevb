-- Mimiquin, "the photographic fanatic with the power of mimicry" (weird route battle 1). Its
-- idle bob (5 frames, 2 video frames each) and its copy of Kris are cut from the video.
local Mimiquin, super = Class(EnemyBattler)


function Mimiquin:init()
    super.init(self)
    self.name = "Mimiquin"
    self.width, self.height = 28, 66
    self.max_health = 999
    self.health = 999
    self.attack = 1
    self.defense = 0
    self.money = 0
    self.spare_points = 0
    self.tired = false
    self.disable_mercy = true
    self.dialogue_offset = { -10, -40 }
    self.check = "Mimiquin - The photographic fanatic\nwith the power of mimicry.\n* This mannequin won't wear your jacket,\nIt will wear you instead."
    self.text = {}
    self:registerAct("Help", "...")
    self.form = "mannequin"
end

function Mimiquin:onAdd(parent)
    super.onAdd(self, parent)
    if not self.look then
        self.look = Sprite("weird/mimiquin/idle", 0, 0)
        self:addChild(self.look)
        self:setForm("mannequin")
    end
end

--- "mannequin" or "dopple" (its copy of Kris): both bob on a 5-frame loop at 1/12 s.
function Mimiquin:setForm(form)
    self.form = form
    self.look:setSprite(form == "dopple" and "weird/mimiquin/dopple_idle" or "weird/mimiquin/idle")
    self.look:play(1 / 12, true)
    -- (video, native px: the mannequin's box at 198,81 and the copy's at 196,68; this battler is
    -- 28x66 standing on 226,143, so its top left is 212,77)
    if form == "dopple" then
        self.look.x, self.look.y = -16, -9
    else
        self.look.x, self.look.y = -14, 4
    end
end

function Mimiquin:flash()
    if self.look then self.look:flash() end
end

function Mimiquin:update()
    super.update(self)
    -- Help's description: how much more HP Kris has to lose before it works
    local kris = Game.battle and Game.battle.party[1]
    if kris then
        local left = math.max(0, kris.chara:getHealth() - 50)
        for _, a in ipairs(self.acts) do
            if a.name == "Help" then a.description = "...\n" .. left .. " HP?" end
        end
    end
end

function Mimiquin:onAct(battler, name)
    if name == "Check" then
        if Game.battle.turn_count > 1 then
            return "* Mimiquin - The photographic fanatic\nwith the power of mimicry."
        end
        return { "* Mimiquin - The photographic fanatic\nwith the power of mimicry.",
            "* This mannequin won't wear your jacket,\nIt will wear you instead." }
    elseif name == "Help" then
        if battler.chara:getHealth() > 50 then
            return "* You called for help...\n* Nobody came. Not yet."
        end
        -- (video 103.6: the moment Help is picked the battle cuts straight to black; the rest is
        -- the cutscene's)
        Game.battle.encounter.helped = true
        Game.battle.encounter:cutToBlack()
        return
    end
    return super.onAct(self, battler, name)
end

return Mimiquin
