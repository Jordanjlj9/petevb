-- The scripted "Pete shoots Kris" moment from the intro (intro video ~0:55-1:05).
--   1. Hard cut to black: party in battle poses on the left, Pete as a white outline on the right,
--      twirling his revolver. A big green bullet flies in and stops right in front of Kris.
--   2. Kris's SOUL shows up (red), flashes, and turns green with a burst. "Press [Z]" appears.
--   3. Z: Kris raises a shield, the bullet turns pale and shatters.
--   4. The SOUL zips to the middle (green trail), Pete slides off to the right.
--   5. Three shots (blue from up-right, red from the right, blue from down-right). Arrow keys
--      (diagonals too) swing the shield; it flashes red when it blocks.
-- `self.done` is set when it's over; the cutscene waits on it.
---@class ShieldAmbush : Object
local ShieldAmbush, super = Class(Object)

local SOUL_HOME_X, SOUL_HOME_Y = 277, 240
local RADIUS = 57
local SHIELD_LEN = 135

function ShieldAmbush:init()
    super.init(self, 0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
    self:setParallax(0, 0)

    self.done = false
    self.state = "intro"
    self.timer = Timer()
    self:addChild(self.timer)

    -- Party, Kristal's battle sprites at 2x, placed like the video
    self.kris = self:addPartySprite("party/kris/dark/battle/idle", 124, 190, true)
    self.susie = self:addPartySprite("party/susie/dark/battle/idle", 104, 262, true)
    self.ralsei = self:addPartySprite("party/ralsei/dark/battle/idle", 122, 378, true)

    -- Pete: white outline, twirling the gun
    self.pete = Sprite("ambush/pete_outline", 480, 190)
    self.pete:setOrigin(0.5, 0.5)
    self.pete:setScale(2)
    self.pete:play(0.08, true)
    self:addChild(self.pete)

    -- SOUL on Kris's chest
    self.soul_x, self.soul_y = 124, 168
    self.soul = Sprite("player/heart", self.soul_x, self.soul_y)
    self.soul:setOrigin(0.5, 0.5)
    self.soul:setColor(1, 0.85, 0.85)
    self.soul.visible = false
    self:addChild(self.soul)

    self.angle = 0
    self.target_angle = 0
    self.flash = 0
    self.show_shield = false
    self.bullets = {}
    self.trail = {}

    self:startSequence()
end

function ShieldAmbush:addPartySprite(path, x, y, animate)
    local spr = Sprite(path, x, y)
    spr:setOrigin(0.5, 1)
    spr:setScale(2)
    if animate then spr:play(0.2, true) end
    self:addChild(spr)
    return spr
end

function ShieldAmbush:startSequence()
    self.timer:script(function(wait)
        -- The big green bullet flies in and stops in front of Kris
        Assets.playSound("bigcut")
        self.big = Sprite("bullets/green_bullet_1", 300, 172)
        self.big:setOrigin(0.5, 0.5)
        self.big:setScale(0.8)
        self:addChild(self.big)
        self.big:slideTo(222, 172, 0.25, "out-cubic")
        self.timer:tween(0.25, self.big, { scale_x = 2, scale_y = 2 }, "out-cubic")
        self.soul.visible = true
        wait(0.25)
        self.soul:setColor(1, 0, 0)
        wait(2.0)

        -- Flash, then green with a burst
        self.soul:setColor(1, 1, 1)
        Assets.playSound("noise")
        wait(0.12)
        self.soul:setColor(0, 1, 0)
        Assets.playSound("bell")
        local burst = Sprite("player/heart", self.soul_x, self.soul_y)
        burst:setOrigin(0.5, 0.5)
        burst:setColor(0, 0.35, 0)
        burst.layer = -1
        self:addChild(burst)
        self.timer:tween(0.5, burst, { scale_x = 4, scale_y = 4, alpha = 0 }, "out-quad", function() burst:remove() end)
        wait(1.5)

        -- Wait for Z
        self.state = "prompt"
        while self.state == "prompt" do wait() end

        -- Shield up; the bullet goes pale and shatters
        Assets.playSound("bell_bounce_short")
        self.kris_shield = Sprite("ambush/kris_shield", 146, 168)
        self.kris_shield:setOrigin(0.5, 0.5)
        self.kris_shield:setScale(2)
        self:addChild(self.kris_shield)
        self.big.alpha = 0.6
        wait(0.25)
        self.big.alpha = 1
        self.big:setSprite("bullets/green_bullet")
        self.big:play(0.07, false, function(spr) spr:remove() end)
        Assets.playSound("break2")
        wait(1.0)

        -- SOUL zips to the middle with a trail; Pete slides off
        self.state = "moving"
        self.pete:slideTo(SCREEN_WIDTH + 140, 190, 0.5, "in-quad")
        self.soul:slideTo(SOUL_HOME_X, SOUL_HOME_Y, 0.4, "out-quad")
        wait(0.5)
        self.soul_x, self.soul_y = SOUL_HOME_X, SOUL_HOME_Y

        -- Shield swings in from the top to face right
        self.angle = -math.pi / 2
        self.target_angle = 0
        self.show_shield = true
        self.state = "shield"
        wait(0.6)

        local shots = {
            { -math.pi / 4, "blue" }, { 0, "red" }, { math.pi / 4, "blue" },
        }
        for _, s in ipairs(shots) do
            self:fire(s[1], s[2])
            wait(0.5)
        end
        while #self.bullets > 0 do wait() end
        wait(0.3)

        -- Cut to black
        for _, obj in ipairs({ self.kris, self.susie, self.ralsei, self.soul, self.kris_shield }) do
            if obj then obj.visible = false end
        end
        self.show_shield = false
        wait(0.6)
        self.done = true
    end)
end

function ShieldAmbush:fire(from_angle, color)
    local tex = color == "blue" and "bullets/pete_bullet_blue" or "bullets/pete_bullet"
    local dist = 380
    local b = Sprite(tex, self.soul_x + math.cos(from_angle) * dist, self.soul_y + math.sin(from_angle) * dist)
    b:setOrigin(0.5, 0.5)
    b:setScale(2)
    b.rotation = from_angle + math.pi
    b.from = from_angle
    b.physics.speed = 11
    b.physics.direction = from_angle + math.pi
    Assets.playSound("bigcut", 0.6)
    self:addChild(b)
    table.insert(self.bullets, b)
end

function ShieldAmbush:update()
    super.update(self)

    if self.state == "prompt" and Input.pressed("confirm") then
        self.state = "shielding"
    end

    -- SOUL trail while it moves
    if self.state == "moving" then
        table.insert(self.trail, { self.soul.x, self.soul.y, 0.4 })
    end
    for i = #self.trail, 1, -1 do
        local tr = self.trail[i]
        tr[3] = tr[3] - DT
        if tr[3] <= 0 then table.remove(self.trail, i) end
    end

    if self.state == "shield" then
        local dx, dy = 0, 0
        if Input.down("left") then dx = dx - 1 end
        if Input.down("right") then dx = dx + 1 end
        if Input.down("up") then dy = dy - 1 end
        if Input.down("down") then dy = dy + 1 end
        if dx ~= 0 or dy ~= 0 then self.target_angle = math.atan2(dy, dx) end
    end
    local diff = MathUtils.angleDiff(self.target_angle, self.angle)
    local step = 0.4 * DTMULT
    if math.abs(diff) <= step then self.angle = self.target_angle
    else self.angle = self.angle + (diff > 0 and step or -step) end
    if self.flash > 0 then self.flash = self.flash - DTMULT end

    -- Bullets vs shield / SOUL
    for i = #self.bullets, 1, -1 do
        local b = self.bullets[i]
        local d = MathUtils.dist(b.x, b.y, self.soul_x, self.soul_y)
        local facing = math.abs(MathUtils.angleDiff(b.from, self.angle)) < math.rad(30)
        if d <= RADIUS + 6 and facing then
            Assets.playSound("bell", 0.6)
            self.flash = 4
            b:remove()
            table.remove(self.bullets, i)
        elseif d < 10 then
            Assets.playSound("hurt")
            self.soul:shake(4)
            b:remove()
            table.remove(self.bullets, i)
        end
    end
end

function ShieldAmbush:draw()
    Draw.setColor(0, 0, 0, 1)
    love.graphics.rectangle("fill", 0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)

    -- green trail behind the moving SOUL
    local heart = Assets.getTexture("player/heart")
    for _, tr in ipairs(self.trail) do
        Draw.setColor(0, 0.6, 0, tr[3] / 0.4 * 0.6)
        Draw.draw(heart, tr[1], tr[2], 0, 1, 1, heart:getWidth() / 2, heart:getHeight() / 2)
    end

    if self.show_shield then
        local sx, sy = self.soul_x, self.soul_y
        -- reach arc (half octagon on the facing side)
        love.graphics.setLineWidth(1)
        Draw.setColor(0, 0.6, 0, 1)
        local pts = {}
        for i = -2, 2 do
            local a = self.angle + i * (math.pi / 4)
            table.insert(pts, sx + math.cos(a) * RADIUS)
            table.insert(pts, sy + math.sin(a) * RADIUS)
        end
        love.graphics.line(pts)
        -- shield
        local cx, cy = sx + math.cos(self.angle) * RADIUS, sy + math.sin(self.angle) * RADIUS
        local px, py = -math.sin(self.angle) * SHIELD_LEN / 2, math.cos(self.angle) * SHIELD_LEN / 2
        love.graphics.setLineWidth(3)
        if self.flash > 0 then Draw.setColor(1, 0, 0, 1) else Draw.setColor(0.25, 0.25, 1, 1) end
        love.graphics.line(cx - px, cy - py, cx + px, cy + py)
        love.graphics.setLineWidth(1)
    end
    Draw.setColor(1, 1, 1, 1)

    super.draw(self)

    if self.state == "prompt" then
        love.graphics.setFont(Assets.getFont("small"))
        Draw.setColor(1, 1, 1, 1)
        love.graphics.print("Press [Z]", 92, 124)
    end
end

return ShieldAmbush
