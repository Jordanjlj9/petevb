local PeteBullet, super = Class(Bullet)

function PeteBullet:init(x, y, dir, speed)
    super.init(self, x, y, "bullets/pete_bullet")
    self.physics.direction = dir
    self.physics.speed = speed
    self.rotation = dir
end

return PeteBullet
