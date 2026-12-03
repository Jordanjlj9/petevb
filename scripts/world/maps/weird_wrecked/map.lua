-- The wrecked hall: the light on Kris, measured on him in the video (dim blue in the hall, warmer
-- and brighter by the stage).
local map, super = Class(Map)

function map:update()
    super.update(self)
    local p = self.world.player
    if p then
        local k = MathUtils.clamp((p.x / 2 - 480) / 75, 0, 1)
        p:setColor(0.24 + 0.36 * k, 0.21 + 0.31 * k, 0.49 + 0.09 * k)
    end
end

return map
