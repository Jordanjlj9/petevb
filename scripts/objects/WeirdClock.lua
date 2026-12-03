-- The clock a weird-route scene runs on: the video's time, moving in real time, except that it
-- never runs past stop_at. The scene sets stop_at to the time of the next textbox while the
-- current one is still waiting for Z, so the picture waits for the player, not the other way round.
---@class WeirdClock : Object
local WeirdClock, super = Class(Object)

function WeirdClock:init(t0)
    super.init(self, 0, 0)
    self.t = t0
    self.stop_at = nil
end

function WeirdClock:update()
    super.update(self)
    local nt = self.t + DT
    if self.stop_at and nt > self.stop_at then nt = math.max(self.t, self.stop_at) end
    self.t = nt
end

function WeirdClock:fn()
    return function() return self.t end
end

return WeirdClock
