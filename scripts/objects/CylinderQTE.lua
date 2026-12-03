-- "Empty Cylinder", matched to the fight video:
--   * the battle greys out, Pete's loaded cylinder appears in the middle with six double rings around it
--   * one ring at a time (overlapping) gets a small circle in its middle that grows outward;
--     press [Z] as it meets the ring: the ring flashes cyan and that bullet pops out of the cylinder
--   * at the end the rings vanish, "0/6" (bullets left) shows over the cylinder and "+N%" by Pete
-- Each bullet popped is 1% mercy, so a perfect run is +6%.
--
-- Measured at 60 fps (r2 186.3-189.9): the circles grow at a steady 50 px a second from nothing; the
-- first starts 0.11 s after the rings appear and the next one every 5/12 s, so they reach the big
-- ring (r 38-44) on the beat: 0.99 s in, then every 5/12 s (187.34, 187.75, ..., 189.42).
--
-- Extras the recordings don't have:
--   * catch a circle as it crosses the SMALL inner ring (r 24-28, earlier and quicker) and it pops
--     two bullets at once: that one and the next one still loaded (whose ring then goes quiet)
--   * pressing [Z] when no circle is on a ring is a miss: the ring that's growing is lost
--   * mashing [Z] through it (five or more presses inside a second) makes Pete angry: his attacks after that get
--     busier, faster and hit harder (the encounter's "heat", see PeteHeat)
---@class CylinderQTE : Object
local CylinderQTE, super = Class(Object)

local CX, CY = 320, 145
-- ring order follows the video (60 fps): counter-clockwise from the top right:
-- top-right, top-left, left, bottom-left, bottom-right, right
-- (centres measured: 379,63 264,64 190,148 257,227 379,232 455,148)
local SLOTS = {
    { 59, -82 }, { -56, -81 }, { -130, 3 }, { -63, 82 }, { 59, 87 }, { 135, 3 },
}
-- chamber holes in the cylinder sprite (2x), same order as SLOTS
local CHAMBERS = {
    { 16, -28 }, { -16, -28 }, { -32, 0 }, { -16, 28 }, { 16, 28 }, { 32, 0 },
}
local GROW_SPEED = 50       -- px a second
local OUTER_R = 42          -- the big ring (38-44): where the recording presses
local INNER_R = 26          -- the small ring (24-28)
local FIRST = 0.11          -- first circle starts growing
local STAGGER = 5 / 12      -- seconds between one circle starting and the next
local WINDOW = 0.1          -- timing window either side of the big ring
local INNER_WINDOW = 0.06   -- the small ring is tighter
-- Mashing = pressing far faster than the rings come (they need one press every 5/12 s, so at most
-- three in a second): this many presses inside one second. A few mistimed presses don't count.
local SPAM_PRESSES = 5
local SPAM_SPAN = 1.0

function CylinderQTE:init(enemy)
    super.init(self, 0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
    self.layer = BATTLE_LAYERS["above_ui"]
    self.enemy = enemy
    self.done = false
    self.popped = 0
    self.t = 0
    self.grey = 0
    self.state = "intro"
    self.rings = {}
    for i, s in ipairs(SLOTS) do
        self.rings[i] = { x = CX + s[1], y = CY + s[2], start = FIRST + (i - 1) * STAGGER, result = nil, flash = 0 }
    end
    self.loaded = { true, true, true, true, true, true }
    self.misses = 0
    self.presses = {}
    self.spammed = false
    self.font = Assets.getFont("main_mono", 32)
    Assets.playSound("noise")
end

-- The grey-out sits under the battlers: in the video only the background darkens, the party and
-- Pete stay full colour (white sky goes to about 31% brightness).
function CylinderQTE:onAdd(parent)
    super.onAdd(self, parent)
    local qte = self
    local dim = Object(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
    dim.layer = BATTLE_LAYERS["below_battlers"]
    function dim:draw()
        Draw.setColor(0, 0, 0, 0.69 * qte.grey)
        love.graphics.rectangle("fill", 0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
        Draw.setColor(1, 1, 1, 1)
    end
    parent:addChild(dim)
    self.dim = dim
end

function CylinderQTE:onRemove(parent)
    if self.dim then self.dim:remove() end
    local bg = Game.battle and Game.battle.background
    if bg and bg.sky_paused ~= nil then bg.sky_paused = false end
    super.onRemove(self, parent)
end

function CylinderQTE:popShell(i)
    self.loaded[i] = false
    local ring = self.rings[i]
    local a = math.atan2(ring.y - CY, ring.x - CX)
    local shell = Sprite("battle/shell", CX + CHAMBERS[i][1], CY + CHAMBERS[i][2])
    shell:setOrigin(0.5, 0.5)
    shell:setScale(2)
    shell:play(0.04, false)
    shell.physics.speed_x = math.cos(a) * 7
    shell.physics.speed_y = math.sin(a) * 7 - 3
    shell.physics.gravity = 0.7
    shell:fadeOutAndRemove(1.0)
    self:addChild(shell)
end

--- A circle caught on a ring. On the small inner ring it pops two bullets: its own and the next
--- one still in the cylinder (that one's ring is done too).
function CylinderQTE:hit(i, inner)
    local r = self.rings[i]
    r.result = "hit"
    r.flash = 0.5
    r.inner = inner
    local pops = { i }
    if inner then
        for j = i + 1, #self.rings do
            local o = self.rings[j]
            if not o.result and self.loaded[j] then
                o.result = "hit"
                o.flash = 0.5
                o.taken = true
                table.insert(pops, j)
                break
            end
        end
    end
    Assets.playSound("bell")
    if inner then Assets.playSound("bell", 0.7, 1.25) end
    for _, k in ipairs(pops) do
        self.popped = self.popped + 1
        self:popShell(k)
        if self.on_pop then self.on_pop(k) end
    end
end

--- Mashing [Z] makes Pete angry (harder attacks for a while); a clean run calms him down.
function CylinderQTE:judge()
    local enc = Game.battle and Game.battle.encounter
    if not enc then return end
    self.mashed = self.spammed
    if self.mashed then
        enc.heat = math.min(3, (enc.heat or 0) + 1)
    elseif self.misses == 0 and (enc.heat or 0) > 0 then
        enc.heat = enc.heat - 1
    end
end

function CylinderQTE:update()
    super.update(self)
    self.t = self.t + DT
    -- the sky holds still the whole time the cylinder is up (r2 124.67-129.43, r3 51.63-56.37)
    local bg = Game.battle and Game.battle.background
    if bg and bg.sky_paused ~= nil then bg.sky_paused = true end

    if self.state == "intro" or self.state == "rings" then
        self.grey = math.min(1, self.t / 0.5) -- (video 293.1-293.6: the background greys over half a second)
        self.state = "rings"
        -- the earliest ring that is still waiting takes the button press
        local pressed = Input.pressed("confirm")
        if pressed then
            table.insert(self.presses, self.t)
            while self.presses[1] and self.presses[1] < self.t - SPAM_SPAN do table.remove(self.presses, 1) end
            if #self.presses >= SPAM_PRESSES then self.spammed = true end
        end
        local all_done = true
        local active = nil
        for i, r in ipairs(self.rings) do
            if not r.result then
                all_done = false
                local p = self.t - r.start
                if p >= 0 then
                    local rad = p * GROW_SPEED
                    local d_out = math.abs(p - OUTER_R / GROW_SPEED)
                    local d_in = math.abs(p - INNER_R / GROW_SPEED)
                    if pressed and d_out <= WINDOW then
                        pressed = false
                        self:hit(i, false)
                    elseif pressed and d_in <= INNER_WINDOW then
                        pressed = false
                        self:hit(i, true)
                    elseif rad > OUTER_R + WINDOW * GROW_SPEED then
                        r.result = "miss"
                        r.missed_at = self.t
                    elseif not active then
                        active = i
                    end
                end
            end
            if r.flash > 0 then r.flash = r.flash - DT end
        end
        if pressed then
            -- [Z] with no circle on a ring: a miss, and the circle that's growing is lost
            self.misses = self.misses + 1
            Assets.playSound("error")
            if active then
                self.rings[active].result = "miss"
                self.rings[active].missed_at = self.t
            end
        end
        if all_done and self.t > self.rings[#self.rings].start + OUTER_R / GROW_SPEED + 0.2 then
            self.state = "count"
            self:judge()
            self.count_t = 0
            if self.enemy and self.popped > 0 then
                -- the recordings play DELTARUNE's "won" jingle here, not the MERCY sound
                local play = Assets.playSound
                local stub = { setPitch = function() end, setVolume = function() end, stop = function() end }
                Assets.playSound = function(name, ...)
                    if name == "mercyadd" then return stub end
                    return play(name, ...)
                end
                local ok, err = pcall(self.enemy.addMercy, self.enemy, self.popped)
                Assets.playSound = play
                if not ok then error(err) end
                Assets.playSound("won")
                self:addChild(PopText("+" .. self.popped .. "%", self.enemy.x + 20, self.enemy.y - 30,
                    { 1, 1, 0 }, 20, 1.6))
            end
        end
    elseif self.state == "count" then
        self.count_t = self.count_t + DT
        if self.count_t > 1.35 then
            self.grey = math.max(0, 1 - (self.count_t - 1.35) / 0.3)
            if self.count_t > 1.65 then
                self.done = true
                self:remove()
            end
        end
    end
end

function CylinderQTE:drawCylinder(alpha)
    local cyl = Assets.getTexture("battle/cylinder")
    Draw.setColor(1, 1, 1, alpha)
    Draw.draw(cyl, CX, CY, 0, 2, 2, cyl:getWidth() / 2, cyl:getHeight() / 2)
    -- bullets still in the chambers: white caps with a ring, like the video
    for i = 1, 6 do
        if self.loaded[i] then
            local bx, by = CX + CHAMBERS[i][1], CY + CHAMBERS[i][2]
            Draw.setColor(1, 1, 1, alpha)
            love.graphics.circle("fill", bx, by, 13)
            Draw.setColor(0, 0, 0, alpha)
            love.graphics.setLineWidth(2)
            love.graphics.circle("line", bx, by, 13)
            love.graphics.circle("line", bx, by, 7)
            love.graphics.circle("fill", bx, by, 2)
            love.graphics.setLineWidth(1)
        end
    end
end

function CylinderQTE:draw()
    local a = self.grey
    if self.state == "rings" then
        local dark = Assets.getTexture("battle/ring_dark_1")
        local light = Assets.getTexture("battle/ring_light_1")
        for i, r in ipairs(self.rings) do
            local tex = (r.flash > 0 or r.result == "hit") and light or dark
            Draw.setColor(1, 1, 1, a)
            Draw.draw(tex, r.x, r.y, 0, 1, 1, tex:getWidth() / 2, tex:getHeight() / 2)
            local p = self.t - r.start
            local fade = 1
            if r.result == "miss" and r.missed_at then fade = math.max(0, 1 - (self.t - r.missed_at) / 0.2) end
            if (not r.result or (r.result == "miss" and fade > 0)) and p >= 0 then
                local rad = math.max(1, p * GROW_SPEED)
                love.graphics.setLineWidth(2)
                Draw.setColor(0.55, 1, 1, a * fade)
                love.graphics.circle("line", r.x, r.y, rad)
                love.graphics.setLineWidth(1)
            end
        end
    end
    self:drawCylinder(a)

    if self.state == "count" then
        love.graphics.setFont(self.font)
        Draw.setColor(1, 1, 1, a)
        love.graphics.printf((6 - self.popped) .. "/6", CX - 60, CY - 78, 120, "center")
    end
    Draw.setColor(1, 1, 1, 1)
    super.draw(self)
end

return CylinderQTE
