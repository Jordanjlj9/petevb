-- Runs a weird-route scene on a WeirdClock: picture events at the video's times, and the
-- textboxes paced by the player. A page opens at its time with the normal voice and typing speed
-- and waits for Z; the clock (and the picture) carries on under it until the next page, or the next
-- point where the video had no box ("closes"), and holds there until the player has pressed Z.
--   events: { { t, fn }, ... }
--   pages:  { { t, text, actor, face, top = bool, auto = bool, static = bool }, ... }
local Scene = {}

function Scene.run(cutscene, clock, events, pages, closes, t_end)
    local list = {}
    local function add(e) e.n = #list; list[#list + 1] = e end
    for _, e in ipairs(events) do add({ t = e[1], fn = e[2], kind = "event" }) end
    for _, p in ipairs(pages) do add({ t = p[1], page = p, kind = "page" }) end
    for _, t in ipairs(closes or {}) do add({ t = t, kind = "close" }) end
    table.sort(list, function(a, b) if a.t == b.t then return a.n < b.n end return a.t < b.t end)

    local box
    local function open() return box ~= nil and box.parent ~= nil end
    local function waitForPlayer(t)
        if open() then
            clock.stop_at = t
            cutscene:wait(function() return not open() end)
            clock.stop_at = nil
        end
    end
    for _, e in ipairs(list) do
        if e.kind ~= "event" then waitForPlayer(e.t) end
        cutscene:wait(function() return clock.t >= e.t end)
        if e.kind == "event" then
            e.fn()
        elseif e.kind == "page" then
            local p = e.page
            if p.static then Assets.playSound("weird/static") end
            local text = p[2]
            if p.auto then text = text .. "[wait:4]" end
            local _, tb = cutscene:text(text, p[4], p[3], { top = p.top == true, wait = false, auto = p.auto })
            box = tb
        end
    end
    if t_end then
        waitForPlayer(t_end)
        cutscene:wait(function() return clock.t >= t_end end)
    end
end

return Scene
