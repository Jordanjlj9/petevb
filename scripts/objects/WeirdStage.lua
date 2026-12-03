-- The weird route's opening set: Tenna's studio hall with the stage above it, as one picture
-- stitched from the video (weird route 9.75-46), with a camera that pans over it, and the people
-- on it (sprites cut from the video, or Kristal's Kris). Everything is in the video's native
-- pixels (drawn at 2x). Canvas: the hall is rows 190-430 (x 0-865); the stage, 320x240, sits
-- at STAGE_AT once the camera has gone up to it.
---@class WeirdStage : Object
local WeirdStage, super = Class(Object)

WeirdStage.STAGE_AT = { 545, 9 }

function WeirdStage:init()
    super.init(self, 0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
    self:setParallax(0, 0)
    self.layer = WORLD_LAYERS["below_textbox"] or 900
    self.bg_tex = Assets.getTexture("weird/hall/bg")
    self.stage_tex = Assets.getTexture("weird/hall/stage")
    self.cam = { x = 0, y = 190 }
    self.on_stage = false
    self.people = {}
    self.fade = 1        -- black over everything
    self.white = 0
end

--- A person: frames (list of texture paths), position = bottom-left corner in canvas px.
function WeirdStage:addPerson(id, frames, x, y, tint, ox)
    local p = { id = id, frames = {}, x = x, y = y, frame = 1, t = 0, walking = false,
        tint = tint or { 1, 1, 1 }, ox = ox or 0, visible = true, z = 0 }
    for i, f in ipairs(frames) do p.frames[i] = Assets.getTexture(f) end
    self.people[id] = p
    return p
end

--- Walk `id` to (x, y) (bottom-left, canvas px) at `speed` px/s; returns the time it takes.
function WeirdStage:walkTo(id, x, y, speed)
    local p = self.people[id]
    local d = math.sqrt((x - p.x) ^ 2 + (y - p.y) ^ 2)
    local time = d / speed
    p.walk = { fx = p.x, fy = p.y, tx = x, ty = y, t = 0, time = time }
    p.walking = true
    return time
end

function WeirdStage:panTo(x, y, time)
    self.pan = { fx = self.cam.x, fy = self.cam.y, tx = x, ty = y, t = 0, time = math.max(time, 0.001) }
end

function WeirdStage:update()
    super.update(self)
    if self.pan then
        local pn = self.pan
        pn.t = pn.t + DT
        local k = math.min(1, pn.t / pn.time)
        self.cam.x = pn.fx + (pn.tx - pn.fx) * k
        self.cam.y = pn.fy + (pn.ty - pn.fy) * k
        if k >= 1 then self.pan = nil end
    end
    for _, p in pairs(self.people) do
        if p.walk then
            local w = p.walk
            w.t = w.t + DT
            local k = math.min(1, w.t / w.time)
            p.x = w.fx + (w.tx - w.fx) * k
            p.y = w.fy + (w.ty - w.fy) * k
            if k >= 1 then p.walk = nil; p.walking = false end
        end
        if p.walking and #p.frames > 1 then
            -- (5 video frames a step: 0.208 s)
            p.t = p.t + DT
            if p.t >= 5 / 24 then
                p.t = p.t - 5 / 24
                p.frame = p.frame % #p.frames + 1
            end
        elseif not p.walking then
            p.frame = 1
            p.t = 0
        end
        if p.slide then
            local s = p.slide
            s.t = s.t + DT
            local k = math.min(1, s.t / s.time)
            p.x = s.fx + (s.tx - s.fx) * k
            if k >= 1 then p.slide = nil end
        end
    end
end

function WeirdStage:draw()
    love.graphics.push()
    love.graphics.scale(2, 2)
    local cx, cy = math.floor(self.cam.x + 0.5), math.floor(self.cam.y + 0.5)
    Draw.setColor(1, 1, 1, 1)
    if self.on_stage then
        Draw.draw(self.stage_tex, WeirdStage.STAGE_AT[1] - cx, WeirdStage.STAGE_AT[2] - cy)
    else
        Draw.draw(self.bg_tex, -cx, -cy)
    end
    local list = {}
    for _, p in pairs(self.people) do if p.visible then table.insert(list, p) end end
    table.sort(list, function(a, b) return (a.y + a.z) < (b.y + b.z) end)
    for _, p in ipairs(list) do
        local tex = p.frames[p.frame]
        if tex then
            Draw.setColor(p.tint[1], p.tint[2], p.tint[3], 1)
            Draw.draw(tex, math.floor(p.x - cx + p.ox + 0.5), math.floor(p.y - cy - tex:getHeight() + 0.5))
        end
    end
    love.graphics.pop()
    if self.white > 0 then
        Draw.setColor(1, 1, 1, self.white)
        love.graphics.rectangle("fill", 0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
    end
    if self.fade > 0 then
        Draw.setColor(0, 0, 0, self.fade)
        love.graphics.rectangle("fill", 0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
    end
    Draw.setColor(1, 1, 1, 1)
    super.draw(self)
end

return WeirdStage
