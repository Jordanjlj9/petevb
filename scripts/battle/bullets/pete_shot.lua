-- One of Pete's revolver shots. Flies straight at the SOUL.
-- In the shield attack (`shieldable`), it is stopped if the shield faces it.
local PeteShot, super = Class(Bullet)

---@param color string "red", "blue", "yellow", "white" or "auto" (light blue far away, red within 170 px of the SOUL)
function PeteShot:init(x, y, dir, speed, color, shieldable)
    local tex = "bullets/pete_bullet"
    self.auto_color = color == "auto"
    if color == "blue" or color == "auto" then tex = "bullets/pete_bullet_blue"
    elseif color == "yellow" then tex = "bullets/pete_bullet_yellow"
    elseif color == "white" then tex = "bullets/small_shot_side" end
    super.init(self, x, y, tex)
    self.bullet_shaped = true -- [Z] can burst it right at the SOUL (ShieldSoul)

    self:setScale(2)
    self.physics.direction = dir
    self.physics.speed = speed
    -- The bullet art has its round tip on the LEFT; the tip leads (checked in the recordings)
    self.rotation = dir + math.pi
    self.shieldable = shieldable
    self.damage = 18
end

function PeteShot:update()
    local soul = Game.battle.soul
    if self.auto_color and soul and MathUtils.dist(self.x, self.y, soul.x, soul.y) <= (self.red_dist or 170) then
        self.auto_color = false
        self:setSprite("bullets/pete_bullet")
    end
    if self.shieldable and soul and soul.blocks then
        local d = MathUtils.dist(self.x, self.y, soul.x, soul.y)
        if d <= soul.radius + 6 and soul:blocks(self.x, self.y) then
            soul:onBlock()
            self:remove()
            return
        end
    end
    super.update(self)
end

return PeteShot
