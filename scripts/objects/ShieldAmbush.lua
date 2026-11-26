-- The scripted "Pete shoots Kris" moment from the intro.
--   1. Screen cuts to black; party (battle sprites) on the left, Pete's outline on the right.
--   2. Pete fires a big green bullet that stops right in front of Kris.
--   3. Kris's SOUL appears and turns green, "Press [Z]" shows up.
--   4. Pressing Z raises Kris's shield and knocks the bullet away.
--   5. Short green-SOUL shield section: bullets fly at the SOUL, arrow keys turn the shield to block them.
-- Set `self.done` when finished; the cutscene waits on it.
---@class ShieldAmbush : Object
local ShieldAmbush, super = Class(Object)

local DIRS = {
    right = 0,
    down = math.pi / 2,
    left = math.pi,
    up = -math.pi / 2,
}

function ShieldAmbush:init()
    super.init(self, 0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
    self:setParallax(0, 0)

    self.done = false
    self.state = "intro"
    self.timer = Timer()
    self:addChild(self.timer)

    -- Party, drawn with Kristal's built-in battle sprites
    self.kris = self:addPartySprite("party/kris/dark/battle/idle", 150, 190)
    self.susie = self:addPartySprite("party/susie/dark/battle/idle", 140, 260)
    self.ralsei = self:addPartySprite("party/ralsei/dark/battle/idle", 150, 330)

    -- White-outline Pete, mid draw (like the video's ambush shot)
    self.pete = Sprite("ambush/pete_outline", 470, 220)
    self.pete:setOrigin(0.5, 0.5)
    self.pete:setScale(2)
    self.pete:setFrame(1)
    self:addChild(self.pete)

    -- Kris's SOUL
    self.soul_x, self.soul_y = 150, 170
    self.soul = Sprite("player/heart", self.soul_x, self.soul_y)
    self.soul:setOrigin(0.5, 0.5)
    self.soul:setColor(1, 0, 0)
    self.soul.visible = false
    self:addChild(self.soul)

    self.blocked = 0
    self.hits = 0
    self.bullets = {}
    self.facing = "right"

    self:startSequence()
end

function ShieldAmbush:addPartySprite(path, x, y)
    local spr = Sprite(path, x, y)
    spr:setOrigin(0.5, 0.5)
    spr:setScale(2)
    spr:play(0.2, true)
    self:addChild(spr)
    return spr
end

function ShieldAmbush:startSequence()
    self.timer:script(function(wait)
        wait(0.5)

        -- Fire the big green bullet
        Assets.playSound("bigcut")
        self.pete:play(0.08, false)
        self.big_bullet = Sprite("bullets/green_bullet_1", 400, 175)
        self.big_bullet:setOrigin(0.5, 0.5)
        self.big_bullet:setScale(1)
        self:addChild(self.big_bullet)
        self.big_bullet:slideTo(215, 175, 0.35, "out-cubic")
        self.timer:tween(0.35, self.big_bullet, { scale_x = 1.5, scale_y = 1.5 }, "out-cubic")
        wait(0.4)

        -- SOUL appears, then turns green
        self.soul.visible = true
        Assets.playSound("noise")
        wait(0.5)
        self.soul:setColor(0, 1, 0)
        Assets.playSound("bell")
        wait(0.3)

        -- Wait for Z
        self.prompt = Text("Press [Z]", 105, 120, nil, nil, { font = "small" })
        self:addChild(self.prompt)
        self.state = "prompt"
        while self.state == "prompt" do wait() end
        self.prompt:remove()

        -- Shield up, bullet knocked away
        Assets.playSound("bell_bounce_short")
        self.kris_shield = Sprite("ambush/kris_shield", 172, 182)
        self.kris_shield:setOrigin(0.5, 0.5)
        self.kris_shield:setScale(2)
        self:addChild(self.kris_shield)
        -- Bullet shatters against the shield
        self.big_bullet:setSprite("bullets/green_bullet")
        self.big_bullet:play(0.07, false, function(spr) spr:remove() end)
        wait(0.8)

        -- Green SOUL shield section
        self:beginShieldSection()
        wait(0.4)

        local pattern = { "right", "right", "up", "right", "down", "right", "up", "down" }
        for _, from in ipairs(pattern) do
            self:fireAt(from)
            wait(0.55)
        end
        while #self.bullets > 0 do wait() end
        wait(0.4)

        self.done = true
    end)
end

function ShieldAmbush:beginShieldSection()
    self.state = "shield"
    self.soul_x, self.soul_y = 285, 300
    self.soul:slideTo(self.soul_x, self.soul_y, 0.3)

    self.shield = Sprite("ambush/shield_bar", self.soul_x, self.soul_y)
    self.shield:setOrigin(0.5, 0.5)
    self:addChild(self.shield)
    self:updateShield()
end

function ShieldAmbush:updateShield()
    if not self.shield then return end
    local angle = DIRS[self.facing]
    self.shield.x = self.soul_x + math.cos(angle) * 26
    self.shield.y = self.soul_y + math.sin(angle) * 26
    self.shield.rotation = angle
end

function ShieldAmbush:fireAt(from)
    local angle = DIRS[from]
    local dist = 340
    local bullet = Sprite("bullets/pete_bullet", self.soul_x + math.cos(angle) * dist, self.soul_y + math.sin(angle) * dist)
    bullet:setOrigin(0.5, 0.5)
    bullet:setScale(2)
    bullet.rotation = angle + math.pi
    bullet.from = from
    bullet:setPhysics({ speed = 11, direction = angle + math.pi })
    Assets.playSound("swing")
    self:addChild(bullet)
    table.insert(self.bullets, bullet)
end

function ShieldAmbush:update()
    super.update(self)

    if self.state == "prompt" and Input.pressed("confirm") then
        self.state = "shielding"
    elseif self.state == "shield" then
        for dir, _ in pairs(DIRS) do
            if Input.pressed(dir) then
                self.facing = dir
                self:updateShield()
            end
        end
    end

    -- Bullet collisions
    for i = #self.bullets, 1, -1 do
        local b = self.bullets[i]
        local d = MathUtils.dist(b.x, b.y, self.soul_x, self.soul_y)
        if d < 32 and b.from == self.facing then
            Assets.playSound("bell_bounce_short")
            self.shield:flash()
            self.blocked = self.blocked + 1
            b:remove()
            table.remove(self.bullets, i)
        elseif d < 10 then
            Assets.playSound("hurt")
            self.soul:shake(4)
            self.kris:shake(4)
            self.hits = self.hits + 1
            b:remove()
            table.remove(self.bullets, i)
        end
    end
end

function ShieldAmbush:draw()
    Draw.setColor(0, 0, 0, 1)
    Draw.rectangle("fill", 0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
    Draw.setColor(1, 1, 1, 1)
    super.draw(self)
end

return ShieldAmbush
