-- Pete in the weird route's duel that never happens (video 297-305.6): he stands there in his dark
-- crouch; the encounter calls it off. A plain sprite (the normal route's dark Pete frames).
local Pete, super = Class(EnemyBattler)

function Pete:init()
    super.init(self)
    self.name = "Pete"
    self.width, self.height = 60, 70
    self.max_health = 4200
    self.health = 4200
    self.disable_mercy = true
    self.check = "* Pete n VB - He's been waiting\nfor this."
    self.text = {}
end

function Pete:onAdd(parent)
    super.onAdd(self, parent)
    if not self.look then
        self.look = Sprite("enemies/pete_vb/dark", 0, 0)
        self.look:play(1 / 10, true)
        self:addChild(self.look)
    end
end

function Pete:getActiveSprite() return self.look end
function Pete:onHurt() if self.look then self.look:shake(9, 0, 1, 2 / 30, true) end end
function Pete:onHurtEnd() if self.look then self.look:stopShake() end end
function Pete:toggleOverlay() end

return Pete
