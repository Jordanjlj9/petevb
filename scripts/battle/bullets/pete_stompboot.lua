-- The giant boot from turn 8: a black leg with white edges coming down from the top of the screen,
-- the white sole (bullets/boot_sole) and the spiky spur that spins on its heel.
-- The sole hurts; the leg is just scenery.
local StompBoot, super = Class(Bullet)

function StompBoot:init(x, y)
    super.init(self, x, y, "bullets/boot_sole")
    self:setScale(2)
    self.damage = 20
    self.collider = Hitbox(self, 4, 6, 90, 30)
    self.remove_offscreen = false
    self.spur = Sprite("bullets/spur_star", 98 + 4, 10)
    self.spur:setOrigin(0.5, 0.5)
    self:addChild(self.spur)
    self.squash = 0
end

function StompBoot:stamp()
    self.squash = 1
end

function StompBoot:update()
    super.update(self)
    self.spur.rotation = self.spur.rotation + 0.35 * DTMULT
    if self.squash > 0 then self.squash = math.max(0, self.squash - 0.12 * DTMULT) end
    self.scale_y = 2 * (1 - 0.15 * self.squash)
end

function StompBoot:draw()
    -- leg: black with white edges, from the top of the screen down to the boot
    local top = -self.y / self.scale_y - 20
    love.graphics.setColor(0, 0, 0, 1)
    love.graphics.rectangle("fill", 58, top, 26, 2 - top)
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.setLineStyle("rough")
    love.graphics.setLineWidth(1)
    love.graphics.line(58, top, 58, 2)
    love.graphics.line(84, top, 84, 2)
    super.draw(self)
end

return StompBoot
