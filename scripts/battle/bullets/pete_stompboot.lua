-- The giant boot from turn 8 (part 4, 20-32, measured at 15 fps): Pete's black leg with white
-- edges (about 80 px wide) comes down from the top of the screen into a boot (bullets/boot_sole,
-- 2x: toe on the left), a strap across the ankle with a ring, and a big spiky spur on the heel
-- that sticks out to the right. The boot hurts; the leg is just scenery.
-- The bullet's position is the boot's top-left; `tilt` rocks it toe-down around the heel.
local StompBoot, super = Class(Bullet)

function StompBoot:init(x, y)
    super.init(self, x, y, "bullets/boot_sole")
    self:setScale(2)
    self.damage = 20
    self.collider = Hitbox(self, 2, 10, 94, 28)
    self.remove_offscreen = false
    self.spur = Sprite("bullets/spur_star", 110, -5)
    self.spur:setOrigin(0.5, 0.5)
    self.spur:setScale(1.8)
    self:addChild(self.spur)
    self:setOrigin(0, 0)
    self.tilt = 0
end

function StompBoot:update()
    super.update(self)
    self.spur.rotation = self.spur.rotation + 0.25 * DTMULT
    self.rotation = -self.tilt
end

function StompBoot:draw()
    -- leg: black with white edges, from the top of the screen down to the ankle opening
    local top = -(self.y + 40) / self.scale_y - 30
    love.graphics.setLineStyle("rough")
    Draw.setColor(0, 0, 0, 1)
    love.graphics.rectangle("fill", 52, top, 43, 8 - top)
    Draw.setColor(1, 1, 1, 1)
    love.graphics.setLineWidth(1)
    love.graphics.line(51.5, top, 54.5, 8)
    love.graphics.line(96.5, top, 95.5, 8)
    super.draw(self)
    -- strap across the ankle, ring, and the spur's shank
    Draw.setColor(1, 1, 1, 1)
    love.graphics.setLineWidth(3)
    love.graphics.line(54, -1, 63, 3, 72, 4)
    love.graphics.line(79, 3, 104, -3)
    love.graphics.setLineWidth(1)
    Draw.setColor(0, 0, 0, 1)
    love.graphics.circle("fill", 75.5, 4, 3.5)
    Draw.setColor(1, 1, 1, 1)
    love.graphics.circle("line", 75.5, 4, 3.5)
end

return StompBoot
