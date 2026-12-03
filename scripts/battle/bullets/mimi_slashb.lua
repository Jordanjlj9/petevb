-- One of the copy's sword crescents (cut from the video): flies straight at ~360 px/s.
local Slash, super = Class(Bullet)

function Slash:init(x, y, dir)
    super.init(self, x, y, "weird/mimiquin/slash")
    self.physics.direction = dir
    self.physics.speed = 6
    self.rotation = dir - math.pi
    self.damage = 29
    self.collider = Hitbox(self, 4, 6, 12, 56)
    self.remove_offscreen = true
end

return Slash
