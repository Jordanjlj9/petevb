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

    -- When the attack comes round again: the head swoops high where it swooped low, the E's come
    -- thicker (in pairs, every other time), there are more Y's and an extra HAW! in the middle.
    self.round = PeteRound()
    self.flip = self.round % 2 == 1
    local ys, haws = YS, HAWS
    if self.round > 0 then
        ys = TableUtils.copy(YS)
        for _, t in ipairs({ 21.9, 25.4, 29.7, 31.0 }) do table.insert(ys, t) end
        haws = { 20.6, 23.7, 26.5, 33.0 }
    end
    -- Y's
    for _, t in ipairs(ys) do
        self.timer:after(at(t), function() self:shout("letter_y", 6.5) end)
    end
    -- HAW's
    for _, t in ipairs(haws) do
        self.timer:after(at(t), function() self:haw() end)
    end
    return true
end

--- Where the head should be at wave time `t` (linear between the measured points).
function YeeHaw:pathAt(t)
    local x, y = self:rawPathAt(t)
    return x + PATH_DX, y + PATH_DY
end

function YeeHaw:rawPathAt(t)
    local rec = t + T0
    -- (repeat visits: upside down, between the first and the last few points)
    local function py(j)
        if self.flip and j > 1 and j < #PATH - 2 then return 293 - PATH[j][3] end
        return PATH[j][3]
    end
    if rec <= PATH[1][1] then return PATH[1][2], py(1) end
    for i = 1, #PATH - 1 do
        local a, b = PATH[i], PATH[i + 1]
        if rec <= b[1] then
            local k = (rec - a[1]) / (b[1] - a[1])
            return a[2] + (b[2] - a[2]) * k, py(i) + (py(i + 1) - py(i)) * k
        end
    end
    return PATH[#PATH][2], py(#PATH)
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
        -- a stream of E's while it swoops (not right after a HAW)
        self.e_t = (self.e_t or 0) + DT
        if self.e_t >= (self.e_gap or 0.33) and not (self.mouth and self.mouth > 0) then
            self.e_t = 0
            if (self.round or 0) > 0 then
                self.e_gap = MathUtils.random(0.12, 0.2)
                local e = self:shout("letter_e", 7)
                -- every other visit they come in pairs, one above the other
                if self.round % 2 == 0 and e then
                    local e2 = self:shout("letter_e", 7)
                    if e2 then e2.y = e.y + (e.y > 170 and -46 or 46) end
                end
            else
                -- (a steady stream: ~5 a second, r3 23-31)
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
    -- green tether from Pete's chest to VB's head
    if self.head and self.head.visible then
        -- (a solid green band, ~9 px wide at the head tapering to ~4 at his chest, r3 24.0)
        local ax, ay = self.anchor_x, self.anchor_y
        local bx, by = self.head.x + 18, self.head.y + 4
        local dx, dy = bx - ax, by - ay
        local len = math.sqrt(dx * dx + dy * dy)
        if len > 1 then
            local nx, ny = -dy / len, dx / len
            Draw.setColor(0.0, 0.78, 0.0, 1)
            love.graphics.polygon("fill", ax + nx * 2, ay + ny * 2, bx + nx * 4.5, by + ny * 4.5,
                bx - nx * 4.5, by - ny * 4.5, ax - nx * 2, ay - ny * 2)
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
