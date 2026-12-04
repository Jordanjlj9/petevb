-- On-screen touch controls for phones, tablets and browsers (Pete n VB mobile builds), in the
-- style of the DELTARUNE mobile fan ports: chunky purple pixel-art, see-through over the game.
--  * bottom-left: a thumbstick (ring + knob). Push it any way; it presses the arrow keys,
--    diagonals included
--  * bottom-right: Z on top, C below-left, X below-right, as raised round buttons
--  * top-left: a small square button that hides / shows the other controls
-- They press the same keys a keyboard would, so Kristal and the mod work unchanged.
-- Shown on Android/iOS, and in browsers once the screen is touched; on desktop only if the
-- KRISTAL_TOUCH environment variable is set (then the mouse acts as one finger, for testing).

local Touch = {}

local OS = love.system.getOS()
local FORCE = os.getenv("KRISTAL_TOUCH") ~= nil
Touch.enabled = OS == "Android" or OS == "iOS" or OS == "Web" or FORCE
-- in a browser the controls only appear once the screen is touched (keyboards work as usual)
Touch.visible = OS ~= "Web" or FORCE
Touch.hidden = false -- toggled by the square button

if not Touch.enabled then return Touch end

---------------------------------------------------------------------------------------------
-- keys
---------------------------------------------------------------------------------------------
local KEYS = { "up", "down", "left", "right", "z", "x", "c" }
local held = {}       -- key -> number of fingers holding it
local fingers = {}    -- touch id -> { kind = "stick"|"button"|"menu", keys = {}, key = "z" }
local pressed_at = {} -- key -> time it went down
local late = {}       -- releases waiting for the minimum hold time
for _, k in ipairs(KEYS) do held[k] = 0 end

local function press(key)
    held[key] = held[key] + 1
    if held[key] == 1 then
        pressed_at[key] = love.timer.getTime()
        late[key] = nil
        love.keypressed(key, key, false)
    end
end

local function release(key)
    if held[key] <= 0 then return end
    if held[key] == 1 and love.timer.getTime() - (pressed_at[key] or 0) < 0.06 then
        -- a very quick tap: keep the key down for a few frames so the game sees it
        late[key] = (pressed_at[key] or 0) + 0.06
        return
    end
    held[key] = held[key] - 1
    if held[key] == 0 then love.keyreleased(key) end
end

local function releaseLate()
    local now = love.timer.getTime()
    for key, t in pairs(late) do
        if now >= t then
            late[key] = nil
            held[key] = held[key] - 1
            if held[key] == 0 then love.keyreleased(key) end
        end
    end
end

---------------------------------------------------------------------------------------------
-- pixel art (made once, drawn scaled up with nearest filtering)
---------------------------------------------------------------------------------------------
-- palette: the colours are drawn at ALPHA over the game
local ALPHA = 0.62
local C = {
    face = { 88, 78, 128 }, face_hi = { 104, 94, 148 }, rim = { 52, 38, 88 },
    letter = { 50, 42, 88 }, ring = { 52, 40, 86 }, well = { 14, 9, 24 },
    knob = { 66, 54, 108 }, knob_edge = { 80, 68, 124 }, knob_line = { 40, 30, 70 },
    menu = { 98, 82, 140 }, menu_side = { 62, 44, 80 }, menu_dot = { 56, 42, 82 },
}

local GLYPHS = {
    Z = { "#########", "#########", "......###", ".....###.", "....###..", "...###...",
          "..###....", ".###.....", "###......", "#########", "#########" },
    X = { "##.....##", "###...###", ".###.###.", "..#####..", "...###...", "...###...",
          "...###...", "..#####..", ".###.###.", "###...###", "##.....##" },
    C = { "..######.", ".########", "###....##", "##.......", "##.......", "##.......",
          "##.......", "##.......", "###....##", ".########", "..######." },
}

local function rgb(c, k)
    k = k or 1
    return math.min(1, c[1] / 255 * k), math.min(1, c[2] / 255 * k), math.min(1, c[3] / 255 * k)
end

local function newArt(w, h, fn)
    local data = love.image.newImageData(w, h)
    data:mapPixel(function(x, y)
        local c = fn(x + 0.5, y + 0.5)
        if c then
            local r, g, b = rgb(c)
            return r, g, b, 1
        end
        return 0, 0, 0, 0
    end)
    local img = love.graphics.newImage(data)
    img:setFilter("nearest", "nearest")
    return img
end

local function inCircle(x, y, cx, cy, r)
    return (x - cx) ^ 2 + (y - cy) ^ 2 <= r * r
end

local art = nil
local BTN_R = 16 -- button face radius in art pixels
local function makeArt()
    art = {}
    -- raised round button: face on top of a darker rim 3px lower; pressed = face sunk 2px
    for letter, rows in pairs(GLYPHS) do
        for _, down in ipairs({ false, true }) do
            local sink = down and 2 or 0
            local cx, cy = 17, 16 + sink
            local gx, gy = cx - 4.5, cy - 5.5
            art[letter .. (down and "_down" or "")] = newArt(34, 37, function(x, y)
                if inCircle(x, y, cx, cy, BTN_R) then
                    local col, row = math.floor(x - gx), math.floor(y - gy)
                    local line = rows[row + 1]
                    if line and col >= 0 and col < 9 and line:sub(col + 1, col + 1) == "#" then
                        return C.letter
                    end
                    if inCircle(x, y, cx - 3, cy - 4, BTN_R - 4) then return down and C.face_hi or C.face end
                    return C.face
                end
                if inCircle(x, y, 17, 19, BTN_R) then return C.rim end
            end)
        end
    end
    -- stick base: a thick ring around a dark well
    art.base = newArt(74, 74, function(x, y)
        if inCircle(x, y, 37, 37, 29) then return C.well end
        if inCircle(x, y, 37, 37, 36) then return C.ring end
    end)
    -- knob: lighter edge, a thin dark line, then the face
    art.knob = newArt(52, 52, function(x, y)
        if inCircle(x, y, 26, 26, 19) then return C.knob end
        if inCircle(x, y, 26, 26, 20) then return C.knob_line end
        if inCircle(x, y, 26, 26, 25) then return C.knob_edge end
    end)
    -- square button with four dots, lower edge darker
    art.menu = newArt(24, 26, function(x, y)
        local inside = x >= 1 and x <= 23 and y >= 1 and y <= 25
            and not ((x < 2 or x > 22) and (y < 2 or y > 24))
        if not inside then return nil end
        for _, d in ipairs({ { 12, 5.5 }, { 5.5, 11.5 }, { 18.5, 11.5 }, { 12, 17.5 } }) do
            if inCircle(x, y, d[1], d[2], 3.3) then return C.menu_dot end
        end
        if y > 21 then return C.menu_side end
        return C.menu
    end)
end

---------------------------------------------------------------------------------------------
-- layout (relative to where the game is drawn, like the mobile ports: the stick and buttons
-- overlap the game's lower corners)
---------------------------------------------------------------------------------------------
local layout, last_w, last_h = nil, 0, 0

local function computeLayout()
    local w, h = love.graphics.getWidth(), love.graphics.getHeight()
    if layout and w == last_w and h == last_h then return layout end
    last_w, last_h = w, h
    local s = Kristal.getGameScale()
    local gw, gh = SCREEN_WIDTH * s, SCREEN_HEIGHT * s
    local gx, gy = (w - gw) / 2, (h - gh) / 2
    -- size of one art pixel on screen: a button is about 7% of the game's height across... in radius
    local p = math.max(1, math.floor(gh * 0.07 / BTN_R + 0.5))
    local L = { p = p }
    local base_r = 36 * p
    L.stick = {
        x = math.max(base_r + 6, gx - 0.032 * gw),
        y = math.min(h - base_r - 6, gy + 0.786 * gh),
        r = base_r,
        knob_r = 25 * p,
    }
    local bx = gx + 0.808 * gw
    bx = math.min(bx, w - 0.095 * gw - BTN_R * p - 6)
    L.buttons = {
        { key = "z", x = bx, y = gy + 0.667 * gh },
        { key = "c", x = bx - 0.093 * gw, y = gy + 0.79 * gh },
        { key = "x", x = bx + 0.095 * gw, y = gy + 0.79 * gh },
    }
    for _, b in ipairs(L.buttons) do b.r = BTN_R * p end
    L.menu = { x = gx + 0.058 * gw - 12 * p, y = gy + 0.081 * gh - 13 * p, w = 24 * p, h = 26 * p }
    L.menu.x = math.max(6, L.menu.x)
    L.menu.y = math.max(6, L.menu.y)
    layout = L
    return L
end

--- Which direction keys the stick means (8-way, dead zone in the middle).
local function stickKeys(L, dx, dy)
    local keys = {}
    local dist = math.sqrt(dx * dx + dy * dy)
    if dist < L.stick.r * 0.28 then return keys end
    local a = math.atan2(dy, dx) -- 0 = right, pi/2 = down
    local sector = math.floor((a + math.pi / 8) / (math.pi / 4)) % 8
    local map = {
        [0] = { "right" }, [1] = { "right", "down" }, [2] = { "down" }, [3] = { "down", "left" },
        [4] = { "left" }, [5] = { "left", "up" }, [6] = { "up" }, [7] = { "up", "right" },
    }
    for _, k in ipairs(map[sector]) do keys[k] = true end
    return keys
end

local function setStick(f, x, y)
    local L = computeLayout()
    local st = L.stick
    local dx, dy = x - st.x, y - st.y
    local d = math.sqrt(dx * dx + dy * dy)
    local max = st.r - st.knob_r * 0.55
    if d > max then dx, dy = dx / d * max, dy / d * max end
    f.kx, f.ky = dx, dy
    local keys = stickKeys(L, x - st.x, y - st.y)
    for k in pairs(f.keys) do if not keys[k] then release(k) end end
    for k in pairs(keys) do if not f.keys[k] then press(k) end end
    f.keys = keys
end

local function stickFinger()
    for _, f in pairs(fingers) do
        if f.kind == "stick" then return f end
    end
end

function Touch.pressed(id, x, y)
    Touch.visible = true
    local L = computeLayout()
    local m = L.menu
    local pad = 8 * L.p
    if x >= m.x - pad and x <= m.x + m.w + pad and y >= m.y - pad and y <= m.y + m.h + pad then
        fingers[id] = { kind = "menu" }
        Touch.hidden = not Touch.hidden
        return true
    end
    if not Touch.hidden then
        local best, bestd
        for _, b in ipairs(L.buttons) do
            local dd = math.sqrt((x - b.x) ^ 2 + (y - b.y) ^ 2)
            if dd <= b.r * 1.3 and (not bestd or dd < bestd) then best, bestd = b, dd end
        end
        if best then
            fingers[id] = { kind = "button", key = best.key }
            press(best.key)
            return true
        end
        local st = L.stick
        local dd = math.sqrt((x - st.x) ^ 2 + (y - st.y) ^ 2)
        if dd <= st.r * 1.5 and not stickFinger() then
            local f = { kind = "stick", keys = {}, kx = 0, ky = 0 }
            fingers[id] = f
            setStick(f, x, y)
            return true
        end
    end
    -- anywhere else on the right half of the screen counts as Z (handy for reading text)
    if x > love.graphics.getWidth() / 2 then
        fingers[id] = { kind = "button", key = "z" }
        press("z")
        return true
    end
    return false
end

function Touch.moved(id, x, y)
    local f = fingers[id]
    if f and f.kind == "stick" then setStick(f, x, y) end
end

function Touch.released(id)
    local f = fingers[id]
    if not f then return end
    if f.kind == "stick" then
        for k in pairs(f.keys) do release(k) end
    elseif f.kind == "button" then
        release(f.key)
    end
    fingers[id] = nil
end

function Touch.releaseAll()
    for id in pairs(fingers) do Touch.released(id) end
end

---------------------------------------------------------------------------------------------
-- drawing
---------------------------------------------------------------------------------------------
function Touch.draw()
    if not Touch.visible then return end
    if not art then makeArt() end
    local L = computeLayout()
    local p = L.p
    love.graphics.push("all")
    love.graphics.origin()

    -- square button (stays, dimmer, while the rest is hidden)
    love.graphics.setColor(1, 1, 1, Touch.hidden and ALPHA * 0.6 or ALPHA)
    love.graphics.draw(art.menu, L.menu.x, L.menu.y, 0, p, p)

    if not Touch.hidden then
        -- stick
        local st = L.stick
        local f = stickFinger()
        love.graphics.setColor(1, 1, 1, ALPHA)
        love.graphics.draw(art.base, st.x, st.y, 0, p, p, 37, 37)
        local kx, ky = 0, 0
        if f then kx, ky = f.kx, f.ky end
        love.graphics.setColor(1, 1, 1, f and math.min(1, ALPHA + 0.15) or ALPHA)
        love.graphics.draw(art.knob, math.floor(st.x + kx), math.floor(st.y + ky), 0, p, p, 26, 26)

        -- Z / C / X
        for _, b in ipairs(L.buttons) do
            local down = held[b.key] > 0
            local img = art[b.key:upper() .. (down and "_down" or "")]
            love.graphics.setColor(1, 1, 1, down and math.min(1, ALPHA + 0.2) or ALPHA)
            love.graphics.draw(img, b.x, b.y, 0, p, p, 17, 16)
        end
    end
    love.graphics.pop()
end

---------------------------------------------------------------------------------------------
-- hook into LÖVE's callbacks (Kristal has already defined its own)
---------------------------------------------------------------------------------------------
local k_draw = love.draw
local border_set = false
love.draw = function(...)
    if not border_set and Kristal.Config then
        border_set = true
        Kristal.Config["borders"] = "none"
    end
    k_draw(...)
    Touch.draw()
end

local k_update = love.update
love.update = function(...)
    releaseLate()
    return k_update(...)
end

local k_focus = love.focus
love.focus = function(f, ...)
    if not f then Touch.releaseAll() end
    if k_focus then return k_focus(f, ...) end
end

local k_resize = love.resize
love.resize = function(...)
    layout = nil
    if k_resize then return k_resize(...) end
end

love.touchpressed = function(id, x, y) Touch.pressed(id, x, y) end
love.touchmoved = function(id, x, y) Touch.moved(id, x, y) end
love.touchreleased = function(id) Touch.released(id) end

-- fingers also arrive as mouse events: ignore those (the controls handle them)
local k_mp, k_mr, k_mm = love.mousepressed, love.mousereleased, love.mousemoved
love.mousepressed = function(x, y, b, istouch, ...)
    if istouch then return end
    if FORCE and b == 1 then Touch.pressed("mouse", x, y) return end
    return k_mp(x, y, b, istouch, ...)
end
love.mousereleased = function(x, y, b, istouch, ...)
    if istouch then return end
    if FORCE and b == 1 then Touch.released("mouse") return end
    return k_mr(x, y, b, istouch, ...)
end
love.mousemoved = function(x, y, dx, dy, istouch, ...)
    if istouch then return end
    if FORCE and love.mouse.isDown(1) then Touch.moved("mouse", x, y) return end
    return k_mm(x, y, dx, dy, istouch, ...)
end

-- don't let the screen sleep mid-fight
if love.window and love.window.setDisplaySleepEnabled then
    love.window.setDisplaySleepEnabled(false)
end

TOUCH_CONTROLS = Touch
return Touch
