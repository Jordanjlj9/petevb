-- Turn 8 attack, "Tighten your boots, things'll get ugly." Rebuilt from the recording (part 4,
-- 19.95-32.8) at 15 fps. Times below are recording times; the bubble closes at 19.95.
--   20.1   the box spins in (228 px). Pete hops over to the right of the screen and stays there
--   21.03  his giant boot swings in from the top right and kicks the box around (it wobbles
--          wildly); 21.70 it settles 320 wide
--   21.90  the leg comes down from the top and the boot lands in the bottom right of the box
--          (22.23), knocking the whole box down 36 px and back (22.3-22.9)
--   then it taps its toe (23.3, 25.77, 29.63) and stomps (lift, then slam at 24.43, 26.43, 27.43,
--          28.37, 30.30): the box tips 4 degrees around its top-left corner, grey stars and
--          pellets are kicked up out of the top, and come raining back down white
--   31.1   the leg lifts up and away; 32.77 the box spins away
local Stomp, super = Class(Wave)

local T0 = 19.95
local function at(t) return t - T0 end
local CX, CY = 321, 191
local W1, W2, H = 228, 320, 228
local BOOT_X, BOOT_Y = 300, 220      -- boot top-left while it rests (sole bottom at 296)
local DANCE_DX, DANCE_DY = 120, 5  -- where Pete dances, from his usual spot

local STOMPS = { 24.43, 26.43, 27.43, 28.37, 30.30 }
local TAPS = { 23.30, 25.77, 29.63 }
-- the box getting kicked around (21.10-21.70): {time, angle in degrees}
-- (re-measured at 15 fps: it really gets thrown about, nearly a diamond at times, and squashes
-- and stretches as it goes)
local WOBBLE = { { 21.07, 0 }, { 21.13, -45 }, { 21.20, -40 }, { 21.27, 20 }, { 21.33, -45 }, { 21.40, 10 },
    { 21.47, -38 }, { 21.53, -28 }, { 21.60, -5 }, { 21.67, -3 }, { 21.73, 0 } }
-- its outer width and height while it's thrown about
local WOBBLE_W = { { 21.07, 228 }, { 21.20, 250 }, { 21.27, 270 }, { 21.33, 228 }, { 21.40, 200 }, { 21.47, 240 },
    { 21.53, 300 }, { 21.60, 300 }, { 21.67, 310 }, { 21.73, 320 } }
local WOBBLE_H = { { 21.07, 228 }, { 21.20, 205 }, { 21.27, 215 }, { 21.33, 228 }, { 21.40, 250 }, { 21.47, 222 },
    { 21.53, 205 }, { 21.60, 212 }, { 21.67, 222 }, { 21.73, 228 } }
-- the box knocked down by the landing: {time, y offset}
local DROP = { { 22.23, 0 }, { 22.30, 8 }, { 22.37, 22 }, { 22.43, 31 }, { 22.50, 34 }, { 22.57, 36 },
    { 22.63, 35 }, { 22.70, 31 }, { 22.77, 22 }, { 22.83, 16 }, { 22.90, 0 } }
-- box tip after a stomp: {seconds after the slam, degrees}
local TIP = { { 0, 0 }, { 0.03, 2.3 }, { 0.2, 4.0 }, { 0.4, 3.4 }, { 0.53, 1.4 }, { 0.67, 0 } }

local function sample(tbl, t)
    if t <= tbl[1][1] then return tbl[1][2] end
    for i = 1, #tbl - 1 do
        local a, b = tbl[i], tbl[i + 1]
        if t <= b[1] then return a[2] + (b[2] - a[2]) * (t - a[1]) / (b[1] - a[1]) end
    end
    return tbl[#tbl][2]
end

function Stomp:init()
    super.init(self)
    self.time = at(32.77) - 0.3
    self:setArenaSize(W1 - 8, H - 8)
    self:setArenaPosition(CX, CY)
end

function Stomp:onArenaEnter()
    local battle = Game.battle
    local arena = battle.arena
    self.clock = 0
    self.tip_at = nil
    battle:addChild(ArenaSpin(CX, CY, W1))
    local pete = battle.encounter.pete
    self.pete = pete
    self.pete_home = pete and { pete.x, pete.y }
    if pete then self:danceScript(pete) end

    local boot = self:spawnBullet("pete_stompboot", 560, -200)
    boot.collidable = false
    self.boot = boot

    self.timer:script(function(wait)
        local function untilT(r) while self.clock < at(r) do wait() end end
        -- 21.03 it swings in and kicks the box around
        untilT(21.03)
        Assets.playSound("whip_throw_only")
        boot:slideTo(250, -30, 0.1, "out-quad")
        self.wobbling = true
        untilT(21.13)
        Assets.playSound("impact")
        Game.battle:shakeCamera(4)
        -- (the boot stays down on the box's top corner, shoving it about: re-measured at 15 fps)
        boot:slideTo(220, 5, 0.07, "out-quad")
        untilT(21.2)
        boot:slideTo(225, -5, 0.07, "in-out-sine")
        untilT(21.33)
        boot:slideTo(210, -5, 0.07, "in-out-sine")
        untilT(21.45)
        boot:slideTo(305, -8, 0.08, "in-out-sine")
        untilT(21.55)
        boot:slideTo(420, -260, 0.15, "in-quad")
        untilT(21.73)
        self.wobbling = false
        arena.rotation = 0
        arena:setSize(W2 - 8, H - 8)
        -- 21.90 the leg comes down
        untilT(21.90)
        boot:setPosition(BOOT_X + 5, -120)
        boot:slideTo(BOOT_X + 5, BOOT_Y, 0.33, "in-quad")
        untilT(22.23)
        boot.collidable = true
        Assets.playSound("impact")
        Game.battle:shakeCamera(4)
        self.dropping = true
        untilT(22.90)
        self.dropping = false
        arena:setPosition(CX, CY)
        -- toe taps and stomps
        local events = {}
        for _, t in ipairs(TAPS) do table.insert(events, { t, "tap" }) end
        for _, t in ipairs(STOMPS) do table.insert(events, { t - 0.33, "lift" }); table.insert(events, { t, "stomp" }) end
        table.sort(events, function(a, b) return a[1] < b[1] end)
        for _, e in ipairs(events) do
            untilT(e[1])
            if e[2] == "tap" then
                self.timer:tween(0.1, boot, { tilt = 0.12 }, "out-quad", function()
                    self.timer:tween(0.15, boot, { tilt = 0 }, "in-quad")
                end)
                Assets.playSound("bump", 0.6)
            elseif e[2] == "lift" then
                boot:slideTo(BOOT_X, BOOT_Y - 32, 0.3, "out-quad")
            else
                boot:slideTo(BOOT_X, BOOT_Y, 0.04, "in-quad")
                boot.tilt = 0.1
                self.timer:tween(0.4, boot, { tilt = 0 }, "in-out-quad")
                Assets.playSound("impact")
                Game.battle:shakeCamera(3)
                self.tip_at = self.clock
                self:kickUp()
            end
        end
        -- 31.1 the leg lifts up and away (gone by 31.7)
        untilT(31.1)
        boot.collidable = false
        boot:slideTo(BOOT_X + 130, -200, 0.6, "in-quad")
    end)
    return true
end

function Stomp:onStart() end

--- Pete's tap dance (recording, 15 fps): he stands up and hops over to the right (19.95-20.5),
--- kicks the box with his leg out to the left (21.03-21.5), toe-taps, lunges with his leg out to
--- the right on every stomp, crouches back down (31.3) and zips back home (32.3).
function Stomp:danceScript(pete)
    local hx, hy = pete.x, pete.y
    self.timer:script(function(wait)
        local function untilT(r) while self.clock < at(r) do wait() end end
        pete:setAnimation("dark_tapup")
        untilT(20.12)
        pete:slideTo(hx + DANCE_DX, hy + DANCE_DY, 0.35, "out-quad")
        untilT(21.03)
        pete:setAnimation("dark_tapkick")
        untilT(21.53)
        pete:setAnimation("dark_tap")
        for i, t in ipairs(STOMPS) do
            untilT(t - 0.1)
            pete:setAnimation("dark_taplunge")
            local nxt = STOMPS[i + 1]
            local back = t + 0.6
            if nxt and nxt - 0.1 < back + 0.2 then back = nxt - 0.5 end
            untilT(back)
            if i < #STOMPS then pete:setAnimation("dark_tapback") end
        end
        untilT(31.05)
        pete:setAnimation("dark_tapback")
        untilT(31.3)
        pete:setAnimation("dark_tapdown")
        -- 32.3 he zips back to where he was (a blur of afterimages)
        untilT(32.3)
        pete:slideTo(hx, hy, 0.2, "out-quad")
        for _ = 1, 6 do
            Game.battle:addChild(AfterImage(pete, 0.5, 0.05))
            wait(0.05)
        end
    end)
end

--- A stomp kicks grey stars and pellets up out of the top; they come back down white.
--- When the attack comes round again they come back down differently: as a curtain with one gap
--- in it (somewhere else every stomp), or slanting in from both sides.
function Stomp:kickUp()
    self.stomp_i = (self.stomp_i or 0) + 1
    local round = PeteRound()
    if round > 0 then
        for k = 1, 4 do
            local star = (k % 2 == 1)
            local g = self:spawnBullet("pete_pellet", BOOT_X + MathUtils.random(-10, 40), 260, MathUtils.random(-3, 1), MathUtils.random(-15, -11), 0, star and "star" or nil)
            g.grey = true
            g.collidable = false
            g.remove_offscreen = true
        end
        local left, right = CX - 150, CX + 130
        if round % 2 == 1 then
            -- the curtain: a pellet every 40 px, minus two next to each other
            local slots = math.floor((right - left) / 40)
            local gap = ((self.stomp_i * 3 + round) % (slots - 1)) + 1
            self.timer:after(0.7, function()
                for i = 0, slots do
                    if i ~= gap and i ~= gap + 1 then
                        self:spawnBullet("pete_pellet", left + i * 40, -10, 0, 5, 0, i % 2 == 0 and "star" or nil)
                    end
                end
            end)
        else
            -- slanting in from both top corners, one after another
            for k = 0, 5 do
                self.timer:after(0.55 + k * 0.09, function()
                    local from_left = k % 2 == 0
                    local x = from_left and (left + k * 18) or (right - k * 18)
                    self:spawnBullet("pete_pellet", x, -10, from_left and 1.6 or -1.6, 5.5, 0, k % 3 == 0 and "star" or nil)
                end)
            end
        end
        return
    end
    local n = 4
    for k = 1, n do
        local star = (k % 2 == 1)
        local x = BOOT_X + MathUtils.random(-10, 40)
        local g = self:spawnBullet("pete_pellet", x, 260, MathUtils.random(-3, 1), MathUtils.random(-15, -11), 0, star and "star" or nil)
        g.grey = true
        g.collidable = false
        g.remove_offscreen = true
        self.timer:after(MathUtils.random(0.5, 1.1), function()
            local fx = MathUtils.random(CX - 140, CX + 120)
            self:spawnBullet("pete_pellet", fx, -10, MathUtils.random(-1, 1), MathUtils.random(4, 6), 0, star and "star" or nil)
        end)
    end
end

function Stomp:update()
    super.update(self)
    self.clock = (self.clock or 0) + DT
    local arena = Game.battle.arena
    if not arena then return end
    local rec = T0 + self.clock
    if self.wobbling then
        arena.rotation = math.rad(sample(WOBBLE, rec))
        arena:setSize(sample(WOBBLE_W, rec) - 8, sample(WOBBLE_H, rec) - 8)
    elseif self.dropping then
        arena:setPosition(CX, CY + sample(DROP, rec))
    elseif self.tip_at then
        -- tip around the top-left corner
        local deg = sample(TIP, self.clock - self.tip_at)
        local a = math.rad(deg)
        local hw, hh = (W2 - 8) / 2, (H - 8) / 2
        -- keep the top-left corner where it is: centre = corner + rotated half-size
        local cx0, cy0 = CX - hw, CY - hh
        arena.rotation = a
        arena:setPosition(cx0 + hw * math.cos(a) - hh * math.sin(a), cy0 + hw * math.sin(a) + hh * math.cos(a))
        if self.clock - self.tip_at > 0.7 then
            self.tip_at = nil
            arena.rotation = 0
            arena:setPosition(CX, CY)
        end
    end
    -- falling stars and pellets vanish at the bottom of the box (like the recording)
    for _, b in ipairs(self.bullets) do
        if b ~= self.boot and (b.physics.speed_y or 0) > 0 and b.y > CY + H / 2 - 6 then b:remove() end
    end
end

function Stomp:onEnd()
    local arena = Game.battle.arena
    if arena then
        arena.rotation = 0
        Game.battle:addChild(ArenaSpin(CX, CY, W2, true))
    end
    local pete = self.pete
    if pete then
        pete.physics.move_target = nil
        if self.pete_home then pete:setPosition(self.pete_home[1], self.pete_home[2]) end
        pete:setAnimation("idle")
    end
end

return Stomp
