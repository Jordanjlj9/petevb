-- Green SOUL with a shield, used by Pete's "Lock and loaded" attack.
-- The SOUL stays put in the middle of the box. Arrow keys (diagonals too) turn the shield,
-- which swings smoothly to the new direction. A thin green octagon shows the shield's reach.
-- Bullets with `shieldable = true` are blocked when the shield faces them (see PeteShot).
---@class ShieldSoul : Soul
local ShieldSoul, super = Class(Soul)

---@param half_arc boolean draw only the half of the reach outline on the shield's side (horse attack)
function ShieldSoul:init(x, y, half_arc)
    super.init(self, x, y, { 0, 1, 0 })
    self.half_arc = half_arc

    self.radius = 60        -- distance from the SOUL to the shield
    self.shield_len = 70    -- length of the shield line
    self.angle = -math.pi / 2
    self.target_angle = self.angle
    self.flash_timer = 0
end

function ShieldSoul:doMovement()
    -- The SOUL itself never moves; read the arrow keys for the shield instead.
    local dx, dy = 0, 0
    if Input.down("left") then dx = dx - 1 end
    if Input.down("right") then dx = dx + 1 end
    if Input.down("up") then dy = dy - 1 end
    if Input.down("down") then dy = dy + 1 end
    if dx ~= 0 or dy ~= 0 then
        self.target_angle = math.atan2(dy, dx)
    end
end

function ShieldSoul:update()
    super.update(self)
    -- Swing toward the target angle along the shortest way round
    local diff = MathUtils.angleDiff(self.target_angle, self.angle)
    local step = 0.45 * DTMULT
    if math.abs(diff) <= step then
        self.angle = self.target_angle
    else
        self.angle = self.angle + (diff > 0 and step or -step)
    end
    if self.flash_timer > 0 then
        self.flash_timer = self.flash_timer - DTMULT
    end
end

--- Whether a bullet at (x, y) is stopped by the shield.
function ShieldSoul:blocks(x, y)
    local a = MathUtils.angle(self.x, self.y, x, y)
    return math.abs(MathUtils.angleDiff(a, self.angle)) < math.rad(30)
end

function ShieldSoul:onBlock()
    self.flash_timer = 4
    Assets.playSound("bell", 0.6)
end

function ShieldSoul:draw()
    -- Reach octagon (drawn relative to the SOUL)
    love.graphics.setLineWidth(1)
    Draw.setColor(0, 0.6, 0, 1)
    local pts = {}
    if self.half_arc then
        for i = -8, 8 do
            local a = self.angle + (i / 8) * (math.pi / 2)
            table.insert(pts, math.cos(a) * self.radius)
            table.insert(pts, math.sin(a) * self.radius)
        end
    else
        for i = 0, 8 do
            local a = (i / 8) * math.pi * 2 + math.pi / 8
            table.insert(pts, math.cos(a) * self.radius)
            table.insert(pts, math.sin(a) * self.radius)
        end
    end
    love.graphics.line(pts)

    -- Shield line, perpendicular to the facing direction
    local cx, cy = math.cos(self.angle) * self.radius, math.sin(self.angle) * self.radius
    local px, py = -math.sin(self.angle) * self.shield_len / 2, math.cos(self.angle) * self.shield_len / 2
    love.graphics.setLineWidth(3)
    if self.flash_timer > 0 then
        Draw.setColor(1, 0, 0, 1)
    else
        Draw.setColor(0.25, 0.25, 1, 1)
    end
    love.graphics.line(cx - px, cy - py, cx + px, cy + py)
    love.graphics.setLineWidth(1)
    Draw.setColor(1, 1, 1, 1)

    super.draw(self)
end

return ShieldSoul
