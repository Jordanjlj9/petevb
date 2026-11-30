-- "Empty Cylinder", matched to the fight video:
--   * the battle greys out, Pete's loaded cylinder appears in the middle with six double rings around it
--   * one ring at a time (overlapping) gets a small circle in its middle that grows outward;
--     press [Z] as it meets the ring: the ring flashes cyan and that bullet pops out of the cylinder
--   * at the end the rings vanish, "0/6" (bullets left) shows over the cylinder and "+N%" by Pete
-- Each bullet popped is 1% mercy, so a perfect run is +6%.
---@class CylinderQTE : Object
local CylinderQTE, super = Class(Object)

local CX, CY = 320, 145
-- ring order follows the video (60 fps): counter-clockwise from the top right:
-- top-right, top-left, left, bottom-left, bottom-right, right
local SLOTS = {
    { 55, -85 }, { -50, -85 }, { -135, 5 }, { -55, 75 }, { 55, 75 }, { 130, 5 },
}
-- chamber holes in the cylinder sprite (2x), same order as SLOTS
local CHAMBERS = {
    { 16, -28 }, { -16, -28 }, { -32, 0 }, { -16, 28 }, { 16, 28 }, { 32, 0 },
}
local RING_R = 31          -- where the growing circle has to be when you press
-- On the beat of the music, like the video: the first bullet is due 1.12 s after the QTE starts and
-- one more every 0.417 s (Susie: 187.34, 187.75, 188.17, 188.58, 189.00, 189.42), each circle
-- growing for 0.75 s first.
local GROW_TIME = 0.75     -- seconds for the circle to grow from nothing to the ring
local FIRST = 1.12 - GROW_TIME
local STAGGER = 5 / 12     -- seconds between one ring starting and the next
local WINDOW = 0.12        -- timing window either side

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

function CylinderQTE:update()
    super.update(self)
    self.t = self.t + DT
    -- the sky holds still while the cylinder spins (r2 124.6-127.5)
    local bg = Game.battle and Game.battle.background
    if bg and bg.sky_paused ~= nil then bg.sky_paused = self.t < 3.0 and not self.finished end

    if self.state == "intro" or self.state == "rings" then
        self.grey = math.min(1, self.t / 0.25)
        self.state = "rings"
        -- the earliest ring that is still waiting takes the button press
        local pressed = Input.pressed("confirm")
        local all_done = true
        for i, r in ipairs(self.rings) do
            if not r.result then
                all_done = false
                local p = self.t - r.start
                if p >= 0 then
                    if pressed and math.abs(p - GROW_TIME) <= WINDOW then
                        r.result = "hit"
                        r.flash = 0.5
                        pressed = false
                        self.popped = self.popped + 1
                        Assets.playSound("bell")
                        self:popShell(i)
                        if self.on_pop then self.on_pop(i) end
                    elseif p > GROW_TIME + WINDOW then
                        r.result = "miss"
                    end
                end
            end
            if r.flash > 0 then r.flash = r.flash - DT end
        end
        if pressed and Input.pressed("confirm") then
            -- pressed with nothing in the window
            Assets.playSound("error")
        end
        if all_done and self.t > self.rings[#self.rings].start + GROW_TIME + 0.2 then
            self.state = "count"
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
            if not r.result and p >= 0 then
                local rad = math.max(1, RING_R * (p / GROW_TIME))
                love.graphics.setLineWidth(2)
                Draw.setColor(0.55, 1, 1, a)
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
