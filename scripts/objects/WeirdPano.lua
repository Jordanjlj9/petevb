-- A camera moving over a backdrop stitched from the video (pano/*.lua holds the camera, one entry
-- per video frame), with Kris walking on it (Kristal's own walk frames, tinted by the room's light).
-- Used for the walk through the wrecked hall (weird route video 243.0-267.6).
---@class WeirdPano : Object
local WeirdPano, super = Class(Object)

function WeirdPano:init(texture, data, clock)
    super.init(self, 0, 0)
    self:setParallax(0, 0)
    self.tex = Assets.getTexture(texture)
    self.data = modRequire("pano." .. data)
    self.clock = clock
    self.kris = {}
    for i = 1, 4 do self.kris[i] = Assets.getTexture("party/kris/dark/walk/right_" .. i) end
    self.kris_up = Assets.getTexture("party/kris/dark/walk/up_1")
    self.fade = 1
end

-- Kris in the wrecked hall (pano px, sprite top left), fitted to the video frame by frame
local WALK = {
    -- t from, t to, x from, x to
    { 246.88, 249.2, 6.1, 158.7 },
    { 249.2, 255.45, 159.8, 552.0 },
    { 257.45, 259.70, 552.9, 691.0 },
}
local function krisAt(t)
    if t < WALK[1][1] then return 6, false end
    for i, w in ipairs(WALK) do
        if t < w[2] then
            if t >= w[1] then return w[3] + (w[4] - w[3]) * (t - w[1]) / (w[2] - w[1]), true, w[1] end
            return WALK[i - 1][4], false
        end
    end
    return WALK[#WALK][4], false
end

function WeirdPano:draw()
    local t = self.clock()
    local d = self.data
    local i = math.max(1, math.min(#d.cam, math.floor((t - d.t0) * 24) + 1))
    local cx, cy = d.cam[i][1], d.cam[i][2] + d.oy
    love.graphics.push()
    love.graphics.scale(2, 2)
    Draw.setColor(1, 1, 1, 1)
    Draw.draw(self.tex, -cx, -cy)
    local kx, walking, since = krisAt(t)
    local frame = 1
    if walking then
        -- (2, 3, 4, 1, ... each held five video frames)
        frame = (math.floor((t - since) * 24 / 5) + 1) % 4 + 1
    end
    -- the room's light: dim blue in the hall, warmer and brighter by the stage
    local k = MathUtils.clamp((kx - 470) / 75, 0, 1)
    Draw.setColor(0.24 + 0.36 * k, 0.21 + 0.31 * k, 0.49 + 0.09 * k, 1)
    local ky = (frame == 2 or frame == 4) and 315 or 316
    -- (264.46: he looks up at the stage as the camera goes up to it)
    local tex = t >= 264.46 and self.kris_up or self.kris[frame]
    Draw.draw(tex, math.floor(kx - cx + 0.5), ky - cy)
    love.graphics.pop()
    if self.fade > 0 then
        Draw.setColor(0, 0, 0, self.fade)
        love.graphics.rectangle("fill", 0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
    end
    Draw.setColor(1, 1, 1, 1)
    super.draw(self)
end

return WeirdPano
