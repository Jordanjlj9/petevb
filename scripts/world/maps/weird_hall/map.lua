-- Tenna's hall: the light on Kris and Toriel. The hall is dim (measured on them in the video:
-- video colour / sprite colour); up on the stage they're fully lit, and the stairs blend the two.
local map, super = Class(Map)

local DIM = {
    kris = { 0.39, 0.30, 0.56 },
    toriel_hood = { 0.39, 0.31, 0.68 },   -- (her frames are cut from the lit stage)
}

local function light(chara)
    local dim = DIM[chara.actor.id] or DIM.kris
    -- feet at native y 262 (foot of the stairs) and below: dim; 200 (top of the stairs): lit
    local k = MathUtils.clamp((262 - chara.y / 2) / 62, 0, 1)
    if chara.weird_lit then k = 1 end
    chara:setColor(dim[1] + (1 - dim[1]) * k, dim[2] + (1 - dim[2]) * k, dim[3] + (1 - dim[3]) * k)
end

function map:update()
    super.update(self)
    local p = self.world.player
    if p then light(p) end
    for _, f in ipairs(self.world.followers) do light(f) end
    -- Near the stairs and on the stage the camera keeps to the stage (the backdrop is black to the
    -- left of it, where the video's camera never went).
    if p then
        local up = p.y / 2 < 300 and p.x / 2 > 480
        if up ~= self.stage_cam then
            self.stage_cam = up
            if up then
                self.world.camera:setModifier("bounds", { 528 * 2, 0, (865 - 528) * 2, 430 * 2 }, 16)
            else
                self.world.camera:setModifier("bounds", nil, 16)
            end
        end
    end
end

return map
