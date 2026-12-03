-- Distract-turn attack "A friend for a friend, let them have some fun!" (part 3, 15.6-35.5),
-- rebuilt from the recording at 10 fps:
--  * Pete (dark) hugs VB, throws its head out on a green tether and stands facing us holding it
--  * VB's head swoops up and down in front of him hollering a Y and streams of E's to the left
--  * three times (20.6, 26.5, 33.0) it yells a big green "HAW!" that drifts left. Green: let it hit
--    the SOUL and it bounces straight back into VB's face, which gets knocked back big and dazed
--  * at the end the head is pulled back in and Pete turns back round
-- Times below are recording times; the speech bubble closes and the box spins in at 15.6 (the
-- wave runs from then, Kristal's DEFENDINGBEGIN).
-- Letters (measured at 10 fps, 18-20.5): one every third of a second or so, flying left fast and
-- speeding up (about 200 px/s at first, 400 px/s by the left edge).
local YeeHaw, super = Class(Wave)

local T0 = 15.6
local function at(t) return t - T0 end

-- head path: {time, x, y}
local PATH = {
    { 17.4, 400, 165 }, { 18.0, 392, 189 }, { 18.4, 370, 269 }, { 18.8, 365, 230 }, { 19.0, 365, 171 },
    { 19.6, 385, 36 }, { 19.8, 395, 47 }, { 20.0, 396, 134 }, { 20.5, 388, 224 }, { 20.6, 380, 205 },
    { 21.3, 368, 220 }, { 21.4, 365, 235 }, { 22.6, 364, 246 }, { 23.0, 380, 260 }, { 23.5, 398, 127 },
    { 24.1, 389, 20 }, { 24.5, 364, 63 }, { 25.0, 366, 208 }, { 25.5, 385, 273 }, { 26.0, 394, 220 },
    { 26.4, 384, 165 }, { 27.0, 368, 153 }, { 27.3, 366, 153 }, { 28.4, 364, 153 }, { 29.0, 384, 81 },
    { 29.4, 399, 25 }, { 30.0, 388, 66 }, { 30.5, 359, 198 }, { 31.0, 370, 267 }, { 31.5, 390, 203 },
    { 32.0, 395, 54 }, { 32.3, 391, 20 }, { 32.6, 371, 161 }, { 32.9, 363, 184 }, { 33.5, 341, 172 },
    { 33.8, 338, 173 },
}
-- the PATH points were measured on the head's top-left; the sprite is centred (checked against
-- the recording frame by frame: +25, +28)
local PATH_DX, PATH_DY = 25, 28

local HAWS = { 20.6, 26.5, 33.0 }
-- Y at the start of each swoop, then E's
local YS = { 18.1, 19.1, 22.7, 24.2, 28.5, 30.1, 31.6 }

function YeeHaw:init()
    super.init(self)
    self.time = -1
    self:setArenaSize(136, 320)
    self:setArenaPosition(147, 193)
    -- Pete starts hugging VB as the dialogue ends (15.6, before the box spins in)
    self.pete = Game.battle.encounter.pete
    self.pete:setAnimation("dark_vbout")
end

function YeeHaw:onStart()
    if Game.battle.soul then Game.battle.soul:setColor(0, 1, 0) end
end

function YeeHaw:onArenaEnter()
    local battle = Game.battle
    local arena = battle.arena
    local cx, cy = arena:getCenter()
    battle:addChild(ArenaSpin(cx, cy, 160))
    if battle.soul then battle.soul:setColor(0, 1, 0) end

    local pete = self.pete
    self.anchor_x, self.anchor_y = pete.x - 6, pete.y - 82

    local head = Sprite("bullets/vb_head", self.anchor_x, self.anchor_y)
    head:setOrigin(0.5, 0.5)
    head:setScale(2)
    head:setFrame(1)
    head.layer = BATTLE_LAYERS["above_bullets"]
    head.visible = false
    battle:addChild(head)
    self.head = head
    self.clock = 0
    self.hurt = nil

    self.timer:script(function(wait)
        local function untilT(rec) while self.clock < at(rec) do wait() end end
        -- (16.9) the head comes out of his chest to its first spot
        untilT(16.9)
        head.visible = true
        head:slideTo(PATH[1][2] + PATH_DX, PATH[1][3] + PATH_DY, 0.5, "out-quad")
        untilT(17.4)
        self.following = true
        -- the last HAW (33.0): it bounces off the SOUL (33.7), smacks VB in the face (33.9) and only
        -- then is the head pulled back in. If it's dodged instead, the head goes back at 33.9.
        untilT(33.0)
        self.last_haw = true
        while not self.final_hit and self.clock < at(35.0) do
            if self.clock >= at(33.9) and not self:hawInFlight() then break end
            wait()
        end
        if self.final_hit then
            -- dazed for a moment, big and pale
            self.following = false
            head:setScale(2.7)
            head:setFrame(23)
            wait(0.1)
            head:setFrame(24)
            wait(0.08)
        end
        -- pulled back in, shrinking away (34.0-34.2)
        self.following = false
        self.hurt = nil
        head:setScale(2)
        head:slideTo(self.anchor_x, self.anchor_y, 0.25, "in-quad")
        for f = 23, 27 do head:setFrame(f); wait(0.05) end
        head.visible = false
        -- (34.27) the head snaps back in and yanks him over to the right edge of the screen (a
        -- white streak where the string whips back); he staggers there, then stomps back and
        -- crouches on his spot again (35.07)
        wait(0.03)
        local hx = pete.x
        self.pete_home_x = hx
        pete:setAnimation("dark_recoil")
        pete.x = hx + 155
        self:whipStreak(hx + 100, pete.y - 196)
        wait(0.44)
        pete:setAnimation("dark_recoilwalk")
        pete:slideTo(hx + 50, pete.y, 0.3)
        wait(0.33)
        pete:setPosition(hx, pete.y)
        pete:setAnimation("dark")
        wait(0.06)
        self:setFinished()
    end)

    -- The first time it's the recording. When the attack comes round again it's new every time:
    -- a fresh swooping path for the head, the Y's and HAW!s at new times (sometimes more of them),
    -- and the E's in a different style (a steady stream, pairs, or volleys of three).
    self.round = PeteRound()
    local ys, haws = YS, HAWS
    if self.round > 0 then
        local rng = PeteRandom()
        self.path = self:makePath(rng)
        haws = {}
        local t = 19.4 + rng:random() * 1.6
        local extra = PeteHeat() > 0 and 0.6 or 0
        while t < 31.0 do
            table.insert(haws, t)
            t = t + 2.4 - extra + rng:random() * 2.6
        end
        table.insert(haws, 33.0)
        ys = {}
        t = 17.9 + rng:random() * 0.5
        while t < 32.4 do
            table.insert(ys, t)
            t = t + 0.8 + rng:random() * 1.2
        end
        self.e_style = ({ "stream", "pairs", "volley" })[rng:random(1, 3)]
        self.e_rng = rng
    end
    -- nothing else is hollered for a moment before each HAW! (and while it's coming out), so you
    -- can always go and meet it without running into an E or a Y
    self.haw_at = {}
    for _, t in ipairs(haws) do table.insert(self.haw_at, at(t)) end
    -- Y's
    for _, t in ipairs(ys) do
        if not self:quietAt(at(t)) then
            self.timer:after(at(t), function() self:shout("letter_y", 6.5) end)
        end
    end
    -- HAW's
    for _, t in ipairs(haws) do
        self.timer:after(at(t), function() self:haw() end)
    end
    return true
end

-- how long before a HAW! nothing else is hollered, and how long after
local QUIET_BEFORE, QUIET_AFTER = 0.3, 0.3 -- (a short breath before it, so it is not too noticeable)

--- Whether wave time `t` is in the quiet stretch just before (or as) a HAW! comes out.
function YeeHaw:quietAt(t)
    for _, h in ipairs(self.haw_at or {}) do
        if t >= h - QUIET_BEFORE and t < h + QUIET_AFTER then return true end
    end
    return false
end

--- A new path for the head (repeat visits): it swoops between high and low in front of Pete like
--- in the recording, but never the same way twice. Same start and end as the recording's.
function YeeHaw:makePath(rng)
    local path = { PATH[1] }
    local t, high = PATH[1][1], rng:random() < 0.5
    while t < 32.4 do
        t = t + 0.35 + rng:random() * 0.55
        local y = high and (20 + rng:random() * 70) or (190 + rng:random() * 83)
        -- now and then it hangs in the middle for a beat
        if rng:random() < 0.2 then y = 130 + rng:random() * 60 end
        table.insert(path, { t, 359 + rng:random() * 41, y })
        high = not high
    end
    table.insert(path, PATH[#PATH - 1])
    table.insert(path, PATH[#PATH])
    return path
end

--- Where the head should be at wave time `t` (linear between the measured points).
function YeeHaw:pathAt(t)
    local x, y = self:rawPathAt(t)
    return x + PATH_DX, y + PATH_DY
end

function YeeHaw:rawPathAt(t)
    local rec = t + T0
    local path = self.path or PATH
    if rec <= path[1][1] then return path[1][2], path[1][3] end
    for i = 1, #path - 1 do
        local a, b = path[i], path[i + 1]
        if rec <= b[1] then
            local k = (rec - a[1]) / (b[1] - a[1])
            return a[2] + (b[2] - a[2]) * k, a[3] + (b[3] - a[3]) * k
        end
    end
    return path[#path][2], path[#path][3]
end

function YeeHaw:shout(tex, speed)
    local h = self.head
    if not h or not h.visible then return end
    local b = self:spawnBullet("pete_letter", h.x - 30, h.y + MathUtils.random(-6, 6), tex, speed)
    b.accel = 0.2
    return b
end

--- The big green HAW!: VB opens wide and it drifts left toward the box.
function YeeHaw:haw()
    local h = self.head
    if not h then return end
    self.mouth = 0.5
    local b = self:spawnBullet("pete_letter", h.x - 40, h.y, "haw", 9)
    b.green = true
    b.wave = self
    b.big = true
    Game.battle:shakeCamera(2)
    Assets.playSound("bigcut", 0.6)
end

--- A green HAW still on its way (to the SOUL or bouncing back to VB).
function YeeHaw:hawInFlight()
    for _, b in ipairs(self.bullets) do
        if b.green and not b:isRemoved() and b.x > -60 then return true end
    end
    return false
end

--- A bounced HAW reached VB: knocked back big and dazed for a second.
function YeeHaw:headHit()
    if self.last_haw then
        Assets.playSound("damage")
        Game.battle:shakeCamera(4)
        self.final_hit = true
        return
    end
    if self.hurt then return end
    local h = self.head
    Assets.playSound("damage")
    Game.battle:shakeCamera(4)
    self.hurt = 0
    self.hurt_x, self.hurt_y = h.x, h.y
end

function YeeHaw:update()
    super.update(self)
    self.clock = (self.clock or 0) + DT
    local h = self.head
    if not h then return end
    if self.hurt then
        -- (21.6-22.5) big dazed head swings back toward Pete and returns
        self.hurt = self.hurt + DT
        local t = self.hurt
        local k = t < 0.4 and t / 0.4 or math.max(0, 1 - (t - 0.4) / 0.5)
        h:setScale(2 + 0.8 * k)
        h.x = self.hurt_x + (520 - self.hurt_x) * k
        h.y = self.hurt_y + (252 - self.hurt_y) * k * 0.5
        h:setFrame(23 + math.floor(t * 8) % 2)
        if t >= 0.9 then
            self.hurt = nil
            h:setScale(2)
        end
        return
    end
    if self.following then
        h.x, h.y = self:pathAt(self.clock)
        -- talking mouth, wide open while it yells HAW
        if self.mouth and self.mouth > 0 then
            self.mouth = self.mouth - DT
            h:setFrame(18 + math.floor(self.clock * 10) % 3)
        else
            h:setFrame(3 + math.floor(self.clock * 15) % 12)
        end
        -- a stream of E's while it swoops (not just before, or right after, a HAW)
        self.e_t = (self.e_t or 0) + DT
        if self.e_t >= (self.e_gap or 0.33) and not (self.mouth and self.mouth > 0)
            and not self:quietAt(self.clock) then
            self.e_t = 0
            local style = self.e_style
            local rng = self.e_rng
            local function rnd(a, b) return rng and (a + rng:random() * (b - a)) or MathUtils.random(a, b) end
            local speed = 6.5 + PeteHeat() * 1.5
            if style == "pairs" then
                -- two at once, one above the other
                self.e_gap = rnd(0.28, 0.4)
                local e = self:shout("letter_e", speed + 0.5)
                local e2 = e and self:shout("letter_e", speed + 0.5)
                if e2 then e2.base_y = e.base_y + (e.base_y > 170 and -46 or 46) end
            elseif style == "volley" then
                -- three in a quick burst, then a breather
                self.e_burst = (self.e_burst or 0) + 1
                if self.e_burst % 3 == 0 then self.e_gap = rnd(0.55, 0.8) else self.e_gap = 0.09 end
                self:shout("letter_e", speed + 1)
            elseif style == "stream" then
                -- a quicker, steadier stream
                self.e_gap = rnd(0.12, 0.2)
                self:shout("letter_e", speed + 0.5)
            else
                -- (the recording: a steady stream, ~5 a second, r3 23-31)
                self.e_gap = MathUtils.random(0.15, 0.26)
                self:shout("letter_e", 6.5)
            end
        end
    end
end

--- The string whipping back into his chest: a white streak, slanting down to the right, that
--- fades in ~0.3 s (34.27-34.55).
function YeeHaw:whipStreak(x, y)
    local streak = Object(x, y)
    streak.layer = BATTLE_LAYERS["above_bullets"]
    streak.draw = function(o)
        love.graphics.setLineStyle("rough")
        love.graphics.setLineWidth(5)
        Draw.setColor(1, 1, 1, o.alpha)
        love.graphics.line(0, 0, 32, 54)
        love.graphics.setLineWidth(1)
        Draw.setColor(1, 1, 1, 1)
    end
    Game.battle:addChild(streak)
    self.timer:tween(0.3, streak, { alpha = 0 }, "in-quad", function() streak:remove() end)
end

function YeeHaw:draw()
    -- the tether from Pete's chest to VB's head: three thin green strings (r3 21.0: 1 px each,
    -- together at both ends and up to ~5 px apart along the middle, like slack strings)
    if self.head and self.head.visible then
        local ax, ay = self.anchor_x, self.anchor_y
        local bx, by = self.head.x + 18, self.head.y + 4
        local dx, dy = bx - ax, by - ay
        local len = math.sqrt(dx * dx + dy * dy)
        if len > 1 then
            local nx, ny = -dy / len, dx / len
            love.graphics.setLineStyle("rough")
            love.graphics.setLineWidth(2)
            Draw.setColor(0.0, 0.78, 0.0, 1)
            for _, spread in ipairs({ -5, 0, 4 }) do
                local pts = {}
                for i = 0, 8 do
                    local s = i / 8
                    local off = spread * math.sin(math.pi * s) ^ 0.6
                    table.insert(pts, ax + dx * s + nx * off)
                    table.insert(pts, ay + dy * s + ny * off)
                end
                love.graphics.line(pts)
            end
            love.graphics.setLineWidth(1)
            Draw.setColor(1, 1, 1, 1)
        end
    end
    super.draw(self)
end

function YeeHaw:onEnd()
    if self.head then self.head:remove() end
    local arena = Game.battle.arena
    if arena then
        local cx, cy = arena:getCenter()
        Game.battle:addChild(ArenaSpin(cx, cy, 160, true))
    end
    local pete = Game.battle.encounter.pete
    if pete then
        if self.pete_home_x then pete.x = self.pete_home_x end
        pete:setAnimation("idle")
    end
end

return YeeHaw
