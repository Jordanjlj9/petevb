-- Plays back a flipbook cut from the video by tools/flipcut.py (flip/*.lua): each
-- entry of the track is { time, frame, x, y } in the video's native pixels; frame 0 hides it.
-- Drawn at 2x like everything else from the video. Starts when added, or follows a scene clock
-- (:sync(clock, start): frame = clock() - start), so it waits whenever the scene waits for Z.
-- The characters themselves, cut out of their backgrounds (transparent), so they stand on the
-- game's own backdrops and nothing of the video's picture comes with them.
FLIP_SPRITES = {
    fl_black = "weird/dark/fl", talk_black = "weird/dark/talk",
    stage_group = "weird/firestage/group", stage_mimi1 = "weird/firestage/mimi1", stage_mimi2 = "weird/firestage/mimi2",
    tenna_bs = "weird/backstage/tenna", group_bs = "weird/backstage/group", duck_bs = "weird/backstage/duck",
}

---@class WeirdFlip : Object
local WeirdFlip, super = Class(Object)

function WeirdFlip:init(data, ox, oy)
    super.init(self, 0, 0)
    if type(data) == "string" then data = modRequire("flip." .. data) end
    self.data = data
    self.ox, self.oy = ox or 0, oy or 0
    self.t = 0
    self.playing = true
    self.loop = false
    self.speed = 1
    self.textures = {}
    for i = 1, data.count do
        self.textures[i] = Assets.getTexture(FLIP_SPRITES[data.name] .. "_" .. i)
    end
    self.cur = data.track[1]
    self.done = false
end

function WeirdFlip:sync(clock, start)
    self.clock, self.start = clock, start
    self:update()
    return self
end

function WeirdFlip:update()
    super.update(self)
    if self.clock then
        self.t = math.max(0, (self.clock() - self.start) * self.speed)
    else
        if not self.playing then return end
        self.t = self.t + DT * self.speed
    end
    if self.t >= self.data.length then
        if self.loop then self.t = self.t % self.data.length else self.t = self.data.length; self.done = true end
    end
    local tr = self.data.track
    -- (tracks are short: a linear scan from the start is fine)
    local cur = tr[1]
    for i = 1, #tr do
        if tr[i][1] <= self.t then cur = tr[i] else break end
    end
    self.cur = cur
end

function WeirdFlip:draw()
    local c = self.cur
    if c and c[2] > 0 then
        local tex = self.textures[c[2]]
        if tex then
            Draw.setColor(1, 1, 1, self.alpha)
            Draw.draw(tex, (c[3] + self.ox) * 2, (c[4] + self.oy) * 2, 0, 2, 2)
        end
    end
    Draw.setColor(1, 1, 1, 1)
    super.draw(self)
end

return WeirdFlip
