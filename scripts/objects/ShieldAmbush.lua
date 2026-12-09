-- The scripted "Pete shoots Kris" moment from the intro (intro recording 55.37 - 65.8).
-- Every position, size, colour and timing below was measured frame by frame (30 fps) from the
-- recording. Times in the comments are recording times; t = 0 is the hard cut to black (55.367).
--
--   55.37  cut to black. Party in their shocked poses, Pete as a dark sprite with a grey edge,
--          the green bullet flies at Kris and grows, the SOUL fades in big and pink -> white -> red.
--   56.17, 56.83, 57.29  heartbeat thuds ("bump")
--   57.47  Kris raises his shield (defend pose), the SOUL goes pale green -> white -> green with a
--          dark green heart burst behind it (no sound).
--   59.70  "Press [Z]" above Kris. The bullet keeps creeping toward him.
--   60.57  [Z]: the bullet flashes pale and bursts (a ring flashes around the SOUL). It only bursts
--          when you press [Z]; until then it keeps creeping toward Kris.
--   61.83  the SOUL zips to the middle (trail, "impact" 62.04 as it lands), Pete slides away.
--   62.37  "heavyswing", the shield swings in from the top, the reach arc draws itself in, three
--          shots come in from the right, up-right and down-right (light blue far away, red when
--          close). Turn the shield with the arrow keys; every block rings the "bell" (63.50, 63.76,
--          64.01 in the recording). A shot you miss hits the SOUL and flies on through.
--   65.08  cut to black ("noise"), 65.79 the room comes back ("noise").
-- Everything after the burst keeps the recording's spacing from the burst (60.57), so the sounds
-- land the same distance apart as in the video.
-- `self.done` is set when it's over; the cutscene waits on it.
---@class ShieldAmbush : Object
local ShieldAmbush, super = Class(Object)

local SOUL_SCALE = 1.5                    -- the SOUL is drawn 1.5x in this scene
local KRIS_SOUL_X, KRIS_SOUL_Y = 123, 163 -- SOUL on Kris's chest
local HOME_X, HOME_Y = 276, 238           -- SOUL position for the shield part
local GREEN = { 0, 0.75, 0 }
local ARC_COLOR = { 0, 0.69, 0 }
local SHIELD_BLUE = { 0.2, 0.2, 0.9 }
local ARC_R = 55.5
-- Shield shape, facing right (u = forward, v = clockwise side): a long line and a shorter one
-- that meets it at one end, like a thin wedge.
local LONG_A, LONG_B = { 59, -62 }, { 59, 69 }
local SHORT_A = { 35, -23 }
local HIT_DIST = 88   -- bullet centre distance at which it touches the shield
local RED_DIST = 170  -- bullets turn from light blue to red this close
-- Pete's outline frames: shown at these times after the cut
local PETE_FRAMES = { 0, 0.167, 0.333, 0.467, 0.7 }

local function topLeftSprite(parent, path, x, y)
    local spr = Sprite(path, x, y)
    spr:setScale(2)
    parent:addChild(spr)
    return spr
end

function ShieldAmbush:init()
    super.init(self, 0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
    self:setParallax(0, 0)

    self.done = false
    self.state = "intro"
    self.t = 0
    self.timer = Timer()
    self:addChild(self.timer)

    -- big heart burst behind everyone
    self.burst = Sprite("player/heart", KRIS_SOUL_X, KRIS_SOUL_Y)
    self.burst:setOrigin(0.5, 0.5)
    self.burst:setColor(0, 0.4, 0)
    self.burst.visible = false
    self.burst.layer = -10
    self:addChild(self.burst)

    -- Party exactly where (and in the poses) the recording has them
    self.kris = topLeftSprite(self, "party/kris/dark/walk/right_1", 106, 134)
    self.susie = topLeftSprite(self, "party/susie/dark/shock_right", 64, 208)
    self.ralsei = topLeftSprite(self, "party/ralsei/dark/surprised_down", 92, 308)

    -- Pete: his sprite with a grey edge (the gun is still smoking from the shot)
    self.pete = topLeftSprite(self, "ambush/pete_outline_1", 300, 128)
    self.pete_frame = 1

    -- The bullet (origin = bottom-right corner of the shell)
    self.big = Sprite("bullets/green_bullet_1", 322, 221)
    self.big:setOrigin(68 / 98, 48 / 51)
    self.big:setScale(0.55)
    self.big.layer = 5
    self:addChild(self.big)
    self.big_x, self.big_y = 322, 221

    -- SOUL
    self.soul_x, self.soul_y = KRIS_SOUL_X, KRIS_SOUL_Y
    self.soul = Sprite("player/heart", self.soul_x, self.soul_y)
    self.soul:setOrigin(0.5, 0.5)
    self.soul:setScale(1.7)
    self.soul:setColor(0.9, 0.45, 0.5)
    self.soul.layer = 10
    self:addChild(self.soul)

    self.ring = Sprite("ambush/heart_outline", 0, 0)
    self.ring:setOrigin(0.5, 0.5)
    self.ring:setScale(SOUL_SCALE)
    self.ring:setColor(0, 0.45, 0)
    self.ring.visible = false
    self.ring.layer = 11
    self:addChild(self.ring)

    self.angle = -math.pi / 2
    self.target_angle = 0
    self.flash = 0
    self.show_shield = false
    self.arc_progress = 0
    self.bullets = {}
    self.trail = {}
    self.show_prompt = false

    self:startSequence()
end

function ShieldAmbush:tweenColor(obj, time, r, g, b)
    local c = { obj.color[1], obj.color[2], obj.color[3] }
    local t = { v = 0 }
    self.timer:tween(time, t, { v = 1 }, "linear")
    self.timer:during(time + 0.02, function()
        obj:setColor(MathUtils.lerp(c[1], r, t.v), MathUtils.lerp(c[2], g, t.v), MathUtils.lerp(c[3], b, t.v))
    end)
end

function ShieldAmbush:startSequence()
    self.timer:script(function(wait)
        -- heartbeat thuds while the shell hangs there (recording 56.17, 56.83, 57.29)
        for _, t in ipairs({ 0.80, 1.47, 1.93 }) do
            self.timer:after(t, function() Assets.playSound("bump") end)
        end
        -- 55.37-55.57: the bullet flies in and grows to full size in front of Kris
        self.timer:tween(0.2, self, { big_x = 284, big_y = 218 }, "linear")
        self.timer:tween(0.2, self.big, { scale_x = 2, scale_y = 2 }, "linear")
        -- the SOUL fades in big and pink, flashes white, then settles red at its normal size
        self:tweenColor(self.soul, 0.2, 1, 1, 1)
        self.timer:tween(0.133, self.soul, { scale_x = 2, scale_y = 2 }, "linear")
        wait(0.267)
        self:tweenColor(self.soul, 0.13, 1, 0, 0)
        self.timer:tween(0.1, self.soul, { scale_x = SOUL_SCALE, scale_y = SOUL_SCALE }, "linear")
        wait(0.2)
        self.creep = true

        -- 57.47: Kris raises his shield, the SOUL turns green
        wait(1.63)
        self.kris:setSprite("party/kris/dark/battle/defend_6")
        self.kris:setPosition(100, 129)
        wait(0.1)
        self:tweenColor(self.soul, 0.033, 0.6, 0.85, 0.6)
        wait(0.033)
        self:tweenColor(self.soul, 0.133, 1, 1, 1)
        wait(0.2)
        self.burst.visible = true
        self.burst:setScale(SOUL_SCALE)
        self.burst.alpha = 0.6
        self.timer:tween(0.6, self.burst, { scale_x = 7, scale_y = 7, alpha = 0 }, "out-quad")
        self:tweenColor(self.soul, 0.2, GREEN[1], GREEN[2], GREEN[3])

        -- 59.70: "Press [Z]"; the shell bursts when you press it (60.57 in the recording)
        wait(1.9)
        self.show_prompt = true
        self.state = "prompt"
        while self.state == "prompt" do wait() end
        self.state = "popped"
        -- (a press before the video's burst waits for it, so nothing after it comes early)
        while self.t < 5.2 do wait() end
        local shift = self.t - 5.2
        self.show_prompt = false
        self.creep = false

        -- [Z]: the shell flashes pale and pops, a ring flashes around the SOUL
        Assets.playSound("bell_bounce_short")
        self.big:setSprite("bullets/green_bullet_2")
        self.big:setScale(2.2)
        self.ring.visible = true
        self.ring:setPosition(self.soul_x, self.soul_y)
        self.ring.alpha = 1
        self.timer:tween(0.2, self.ring, { alpha = 0 }, "linear")
        wait(1 / 30)
        Assets.playSound("break2")
        self.big:setScale(2)
        self.big:setAnimation({ "bullets/green_bullet", 1 / 20, false, frames = { 3, 4, 5, 6, 7 },
            callback = function(spr) spr:remove() end })
        self.big_vx = 13
        while self.t < 6.463 + shift do wait() end

        -- 61.83: the SOUL zips to the middle with a trail, Pete slides off to the right
        self.state = "moving"
        self.timer:tween(0.35, self.pete, { x = self.pete.x + 260 }, "in-quad")
        self.timer:tween(0.33, self, { soul_x = HOME_X, soul_y = HOME_Y }, "linear")
        self.timer:after(0.235, function() Assets.playSound("impact") end) -- 62.04
        wait(0.34)
        self.soul_x, self.soul_y = HOME_X, HOME_Y
        self.state = "alone"
        wait(0.23)
        Assets.playSound("heavyswing") -- 62.37, just before the shield swings in
        wait(0.1)

        -- 62.57: the shield swings in from the top, the reach arc draws itself in
        -- (it swings in pointing up and stays there until you turn it: nothing is blocked by itself)
        self.angle = -math.pi / 2
        self.target_angle = -math.pi / 2
        self.player_turned = false
        self.show_shield = true
        self.state = "shield"
        self.timer:after(0.06, function()
            self.timer:tween(0.15, self, { arc_progress = 1 }, "linear")
        end)

        -- three shots: right, up-right, down-right, blocked (bell) at 63.50, 63.76 and 64.01
        self.timer:after(0.46, function() self:fire(0, 20) end)
        self.timer:after(0.62, function() self:fire(-math.pi / 4, 16.7) end)
        self.timer:after(0.84, function() self:fire(math.pi / 4, 16) end)
        wait(1.0)
        while #self.bullets > 0 do wait() end
        while self.t < 9.71 + shift do wait() end

        -- cut to black (65.08), then back to the room (65.79), each with a "noise"
        Assets.playSound("noise")
        self.blackout = true
        wait(0.7)
        Assets.playSound("noise")
        self.done = true
    end)
end

function ShieldAmbush:fire(from_angle, speed)
    local dist = 400
    local b = Sprite("bullets/pete_bullet_blue",
        HOME_X + math.cos(from_angle) * dist, HOME_Y + math.sin(from_angle) * dist)
    b:setOrigin(0.5, 0.5)
    b:setScale(2)
    b.rotation = from_angle + math.pi
    b.from = from_angle
    b.red = false
    b.physics.speed = speed
    b.physics.direction = from_angle + math.pi
    b.layer = 6
    self:addChild(b)
    table.insert(self.bullets, b)
end

function ShieldAmbush:update()
    super.update(self)
    self.t = self.t + DT

    -- Pete's smoking-gun frames
    local frame = 1
    for i, ft in ipairs(PETE_FRAMES) do
        if self.t >= ft then frame = i end
    end
    if frame ~= self.pete_frame then
        self.pete_frame = frame
        self.pete:setSprite("ambush/pete_outline_" .. frame)
    end

    -- the shell creeps toward Kris while you wait (~5 px a second)
    if self.creep and self.big_x > 240 then
        self.big_x = self.big_x - 4.7 * DT
        self.big_y = self.big_y - 0.7 * DT
    end
    if self.big_vx then self.big_x = self.big_x + self.big_vx * DTMULT end
    if not self.big:isRemoved() then self.big:setPosition(self.big_x, self.big_y) end

    if self.state == "prompt" and Input.pressed("confirm") then
        self.state = "popped"
    end

    -- SOUL + trail
    if self.state == "moving" then
        table.insert(self.trail, 1, { self.soul_x, self.soul_y })
        if #self.trail > 4 then table.remove(self.trail) end
    elseif #self.trail > 0 and self.state ~= "moving" then
        table.remove(self.trail)
    end
    self.soul:setPosition(self.soul_x, self.soul_y)

    if self.state == "shield" then
        -- the arrow keys turn the shield (diagonals too)
        local dx, dy = 0, 0
        if Input.down("left") then dx = dx - 1 end
        if Input.down("right") then dx = dx + 1 end
        if Input.down("up") then dy = dy - 1 end
        if Input.down("down") then dy = dy + 1 end
        if dx ~= 0 or dy ~= 0 then self.target_angle = math.atan2(dy, dx) end
    end
    if self.show_shield then
        local diff = MathUtils.angleDiff(self.target_angle, self.angle)
        local step = 0.35 * DTMULT
        if math.abs(diff) <= step then self.angle = self.target_angle
        else self.angle = self.angle + (diff > 0 and step or -step) end
    end
    if self.flash > 0 then self.flash = self.flash - DTMULT end

    -- Bullets: light blue far away, red up close; blocked by the shield or they hit the SOUL
    for i = #self.bullets, 1, -1 do
        local b = self.bullets[i]
        local d = MathUtils.dist(b.x, b.y, self.soul_x, self.soul_y)
        if not b.red and d <= RED_DIST then
            b.red = true
            b:setSprite("bullets/pete_bullet")
        end
        -- only a shot the shield points at (the three come 45 degrees apart, so one each)
        local fd = MathUtils.angleDiff(b.from, self.angle)
        local facing = math.abs(fd) < math.rad(24)
        if b.caught then
            -- sits against the shield (line flashing red); the bell 2 frames after contact, gone
            -- a frame later (video 63.37 contact, 63.43 bell, 63.47 gone)
            b.caught = b.caught + DT
            self.flash = 2
            if not b.rang and b.caught >= 2 / 30 then
                b.rang = true
                Assets.playSound("bell")
            end
            if b.caught >= 3 / 30 then
                b:remove()
                table.remove(self.bullets, i)
            end
        elseif not b.hit and d <= HIT_DIST and d > 14 and facing then
            b.caught = 0
            b.physics.speed = 0
            self.flash = 2
        elseif not b.hit and d < 12 then
            -- missed: it hits the SOUL and keeps going
            b.hit = true
            Assets.playSound("hurt")
            self.soul:shake(4)
        elseif b.hit and (b.x < -40 or b.x > SCREEN_WIDTH + 40 or b.y < -40 or b.y > SCREEN_HEIGHT + 40) then
            b:remove()
            table.remove(self.bullets, i)
        end
    end
end

local function rot(a, u, v)
    local c, s = math.cos(a), math.sin(a)
    return u * c - v * s, u * s + v * c
end

function ShieldAmbush:drawShield()
    local sx, sy = self.soul_x, self.soul_y
    love.graphics.setLineStyle("rough")

    -- reach arc: half of a 12-sided ring on the right, drawn in from both ends
    if self.arc_progress > 0 then
        Draw.setColor(ARC_COLOR[1], ARC_COLOR[2], ARC_COLOR[3], 1)
        love.graphics.setLineWidth(1)
        local pts = {}
        for i = 0, 6 do
            local a = math.rad(-90 + i * 30)
            table.insert(pts, { sx + math.cos(a) * ARC_R, sy + math.sin(a) * ARC_R })
        end
        -- segments 1..6; reveal the outer ones first
        local order = { 1, 6, 2, 5, 3, 4 }
        local shown = math.floor(self.arc_progress * 6 + 0.001)
        for k = 1, shown do
            local s = order[k]
            love.graphics.line(pts[s][1], pts[s][2], pts[s + 1][1], pts[s + 1][2])
        end
    end

    -- the shield itself
    local ax, ay = rot(self.angle, LONG_A[1], LONG_A[2])
    local bx, by = rot(self.angle, LONG_B[1], LONG_B[2])
    local cx, cy = rot(self.angle, SHORT_A[1], SHORT_A[2])
    love.graphics.setLineWidth(4)
    Draw.setColor(SHIELD_BLUE[1], SHIELD_BLUE[2], SHIELD_BLUE[3], 1)
    love.graphics.line(sx + cx, sy + cy, sx + bx, sy + by)
    if self.flash > 0 then Draw.setColor(1, 0, 0, 1) end
    love.graphics.line(sx + ax, sy + ay, sx + bx, sy + by)
    love.graphics.setLineWidth(1)
end

function ShieldAmbush:draw()
    Draw.setColor(0, 0, 0, 1)
    love.graphics.rectangle("fill", 0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
    if self.blackout then return end

    -- trail behind the moving SOUL
    local heart = Assets.getTexture("player/heart")
    local alphas = { 0.55, 0.35, 0.2, 0.1 }
    for i, tr in ipairs(self.trail) do
        Draw.setColor(GREEN[1], GREEN[2], GREEN[3], alphas[i] or 0.1)
        Draw.draw(heart, tr[1], tr[2], 0, SOUL_SCALE, SOUL_SCALE, 8, 8)
    end
    Draw.setColor(1, 1, 1, 1)

    super.draw(self)

    if self.show_shield then self:drawShield() end

    if self.show_prompt then
        love.graphics.setFont(Assets.getFont("small"))
        Draw.setColor(1, 1, 1, 1)
        love.graphics.print("Press [Z]", 91, 123)
    end
    Draw.setColor(1, 1, 1, 1)
end

return ShieldAmbush
