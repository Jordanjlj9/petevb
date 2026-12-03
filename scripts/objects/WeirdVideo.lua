-- Plays a "patch video" made by tools/vidcut.py (vid/*.lua): a stretch of the reference video,
-- frame for frame, without its textboxes. It keeps its own picture on a canvas and, for each video
-- frame that has gone by, scrolls it (camera pans) and draws the patches that changed.
-- clock: a function giving the video time (seconds) — the scene's clock — so it stays in sync.
---@class WeirdVideo : Object
local WeirdVideo, super = Class(Object)

function WeirdVideo:init(name, clock)
    super.init(self, 0, 0)
    self:setParallax(0, 0)
    self.data = modRequire("vid." .. name)
    self.clock = clock
    self.t = 0
    self.scale = self.data.scale or 2
    self.w, self.h = SCREEN_WIDTH / self.scale, SCREEN_HEIGHT / self.scale
    self.atlases = {}
    for i = 1, self.data.atlases do
        self.atlases[i] = Assets.getTexture("weird/vid/" .. name .. "_" .. i)
    end
    self.quads = {}
    self.frame = 0
    self.fresh = true
end

function WeirdVideo:makeCanvas()
    local c = love.graphics.newCanvas(self.w, self.h)
    c:setFilter("nearest", "nearest")
    return c
end

function WeirdVideo:quad(a, x, y, w, h)
    local key = a * 1e12 + x * 1e8 + y * 1e4 + w * 100 + h
    local q = self.quads[key]
    if not q then
        local tex = self.atlases[a]
        q = love.graphics.newQuad(x, y, w, h, tex:getWidth(), tex:getHeight())
        self.quads[key] = q
    end
    return q
end

function WeirdVideo:update()
    super.update(self)
    self.t = self.t + DT
end

function WeirdVideo:getTime()
    if self.clock then return self.clock() - self.data.t0 end
    return self.t
end

function WeirdVideo:catchUp()
    local frames = self.data.frames
    local target = math.min(#frames, math.floor(self:getTime() * 24) + 1)
    if target <= self.frame and not self.fresh then return end
    local lg = love.graphics
    lg.push("all")
    lg.origin()
    lg.setBlendMode("alpha")
    if self.fresh then
        self.canvas = self:makeCanvas()
        self.canvas2 = self:makeCanvas()
        lg.setCanvas(self.canvas)
        lg.clear(0, 0, 0, 1)
        self.fresh = false
    end
    lg.setColor(1, 1, 1, 1)
    lg.setCanvas(self.canvas)
    for f = self.frame + 1, target do
        local fr = frames[f]
        if fr[1] ~= 0 or fr[2] ~= 0 then
            lg.setCanvas(self.canvas2)
            lg.clear(0, 0, 0, 1)
            lg.draw(self.canvas, fr[1], fr[2])
            self.canvas, self.canvas2 = self.canvas2, self.canvas
            lg.setCanvas(self.canvas)
        end
        for j = 3, #fr, 7 do
            lg.draw(self.atlases[fr[j]], self:quad(fr[j], fr[j + 1], fr[j + 2], fr[j + 3], fr[j + 4]), fr[j + 5], fr[j + 6])
        end
    end
    lg.pop()
    self.frame = math.max(self.frame, target)
end

function WeirdVideo:draw()
    self:catchUp()
    love.graphics.setColor(1, 1, 1, self.alpha)
    love.graphics.draw(self.canvas, 0, 0, 0, self.scale, self.scale)
    love.graphics.setColor(1, 1, 1, 1)
    super.draw(self)
end

return WeirdVideo
