-- Mimiquin's broken white heart (cut from the video). Chases the SOUL; once it touches it, it
-- sticks to it and bites every 0.45 s until Kris is down to a few HP, then breaks apart.
local Heart, super = Class(Bullet)

local HITS = { 31, 28, 29, 31, 29, 30 }

function Heart:init(x, y)
    super.init(self, x, y, "weird/mimiquin/heart")
    self.collidable = false
    self.speed = 70
    self.state = "chase"
    self.t = 0
    self.hits = 0
    self.alpha = 0
end

function Heart:update()
    super.update(self)
    local soul = Game.battle.soul
    self.t = self.t + DT
    self.alpha = math.min(1, self.alpha + DT * 5)
    if not soul then return end
    if self.state == "chase" then
        self.speed = math.min(190, self.speed + 45 * DT)
        local a = MathUtils.angle(self.x, self.y, soul.x, soul.y)
        local d = MathUtils.dist(self.x, self.y, soul.x, soul.y)
        local step = math.min(d, self.speed * DT)
        self.x = self.x + math.cos(a) * step
        self.y = self.y + math.sin(a) * step
        if d < 10 and self.t > 0.6 then
            self.state = "cling"
            self.bite = 0.2
        end
    elseif self.state == "cling" then
        self.x, self.y = soul.x, soul.y
        self.bite = self.bite - DT
        if self.bite <= 0 then
            self.bite = 0.45
            local kris = Game.battle.party[1]
            local hp = kris.chara:getHealth()
            if hp <= 5 then
                self:shatter()
                return
            end
            self.hits = self.hits + 1
            local dmg = HITS[(self.hits - 1) % #HITS + 1]
            if hp - dmg < 4 then dmg = hp - 4 end
            kris:hurt(dmg, true)
            Assets.playSound("hurt")
            soul.inv_timer = 0
        end
    end
end

function Heart:shatter()
    self.state = "gone"
    self.done = true
    Assets.playSound("break2")
    for i = 1, 5 do
        local p = Sprite("weird/mimiquin/heart", self.x, self.y)
        p:setOrigin(0.5, 0.5)
        p:setScale(0.6)
        p.physics.direction = math.rad(-150 + i * 50)
        p.physics.speed = 3
        p.physics.gravity = 0.25
        p.layer = self.layer
        Game.battle:addChild(p)
        p:fadeOutAndRemove(0.6)
    end
    self:remove()
end

return Heart
