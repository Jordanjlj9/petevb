-- "Empty Cylinder": Pete's revolver cylinder appears with six rings around it.
-- One ring at a time lights up and a circle closes in on it; press [Z] when the circle
-- meets the ring to pop that bullet out. The counter shows bullets left (n/6).
-- Each bullet popped gives 1% mercy (shown as "+N%" next to Pete at the end).
---@class CylinderQTE : Object
local CylinderQTE, super = Class(Object)

local CX, CY = 320, 150
local SLOTS = {
    { -56, -96 }, { 56, -96 }, { 130, -6 }, { 56, 84 }, { -56, 84 }, { -130, -6 },
}
local RING_R = 30          -- radius of a ring (sprite drawn at scale 1, 90px cell)
local CLOSE_TIME = 0.9     -- seconds for the closing circle to reach the ring
local WINDOW = 0.13        -- timing window either side, in seconds

function CylinderQTE:init(enemy)
    super.init(self, 0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
    self.layer = BATTLE_LAYERS["above_ui"]
    self.enemy = enemy
    self.done = false
    self.left = 6
    self.popped = 0
    self.active_slot = nil
    self.t = 0
    self.state = "intro"
    self.alpha_ = 0
    self.spin = 0
    self.order = TableUtils.shuffle({ 1, 2, 3, 4, 5, 6 })
    self.step = 0
    self.results = {}
    self.shells = {}
    Assets.playSound("noise")
end

function CylinderQTE:nextRing()
    self.step = self.step + 1
    if self.step > 6 then
        self.state = "outro"
        self.t = 0
        return
    end
    self.active_slot = self.order[self.step]
    self.t = 0
    self.state = "ring"
end

function CylinderQTE:popShell(slot)
    local s = SLOTS[slot]
    local shell = Sprite("battle/shell", CX, CY)
    shell:setOrigin(0.5, 0.5)
    shell:setScale(2)
    shell:play(0.04, true)
    shell.physics.speed_x = s[1] * 0.12
    shell.physics.speed_y = s[2] * 0.12 - 4
    shell.physics.gravity = 0.6
    shell:fadeOutAndRemove(0.8)
    self:addChild(shell)
end

function CylinderQTE:update()
    super.update(self)
    self.t = self.t + DT
    self.spin = self.spin + DT * 2

    if self.state == "intro" then
        self.alpha_ = math.min(1, self.t / 0.3)
        if self.t > 0.5 then self:nextRing() end
    elseif self.state == "ring" then
        local slot = self.active_slot
        if Input.pressed("confirm") and not self.results[slot] then
            if math.abs(self.t - CLOSE_TIME) <= WINDOW then
                self.results[slot] = "hit"
                self.left = self.left - 1
                self.popped = self.popped + 1
                Assets.playSound("bell")
                self:popShell(slot)
            else
                self.results[slot] = "miss"
                Assets.playSound("error")
            end
            self.t = CLOSE_TIME + WINDOW
        end
        if self.t > CLOSE_TIME + WINDOW + 0.15 then
            if not self.results[slot] then
                self.results[slot] = "miss"
                Assets.playSound("error")
            end
            self:nextRing()
        end
    elseif self.state == "outro" then
        if self.t > 0.2 and not self.gave then
            self.gave = true
            if self.enemy and self.popped > 0 then
                self.enemy:addMercy(self.popped)
                local x, y = self.enemy.x + 10, self.enemy.y - 40
                self:addChild(PopText("+" .. self.popped .. "%", x, y, { 1, 1, 0 }, 16, 1.4))
            end
        end
        if self.t > 1.6 then
            self.alpha_ = math.max(0, 1 - (self.t - 1.6) / 0.3)
            if self.t > 1.9 then
                self.done = true
                self:remove()
            end
        end
    end
end

function CylinderQTE:draw()
    local a = self.alpha_
    -- Grey the whole battle out a bit
    Draw.setColor(0.25, 0.25, 0.25, 0.45 * a)
    love.graphics.rectangle("fill", 0, 0, SCREEN_WIDTH, SCREEN_HEIGHT - 155)

    if self.state ~= "outro" or self.t < 0.2 then
        -- Rings
        for i, s in ipairs(SLOTS) do
            local x, y = CX + s[1], CY + s[2]
            local is_active = (self.state == "ring" and self.active_slot == i)
            local tex = Assets.getTexture(is_active and "battle/ring_light_1" or "battle/ring_dark_1")
            Draw.setColor(1, 1, 1, a * ((self.results[i] and not is_active) and 0.35 or 1))
            Draw.draw(tex, x, y, 0, 1, 1, tex:getWidth() / 2, tex:getHeight() / 2)
            if is_active and not self.results[i] then
                local p = math.min(self.t / CLOSE_TIME, 1.2)
                local r = RING_R + (1 - p) * 45
                love.graphics.setLineWidth(2)
                Draw.setColor(0.6, 1, 1, a)
                love.graphics.circle("line", x, y, math.max(r, 2))
                love.graphics.setLineWidth(1)
            end
        end
    end

    -- Cylinder + counter
    local cyl = Assets.getTexture("battle/cylinder")
    Draw.setColor(1, 1, 1, a)
    Draw.draw(cyl, CX, CY, self.spin * 0.5, 2, 2, cyl:getWidth() / 2, cyl:getHeight() / 2)
    love.graphics.setFont(Assets.getFont("main_mono", 16))
    Draw.setColor(1, 1, 1, a)
    love.graphics.printf(self.left .. "/6", CX - 40, CY - 74, 80, "center")
    Draw.setColor(1, 1, 1, 1)
    super.draw(self)
end

return CylinderQTE
