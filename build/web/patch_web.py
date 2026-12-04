# patch_web.py GAME_DIR : make the Kristal + Pete n VB game folder run on love.js (LÖVE 11.4 compiled
# to WebAssembly). love.js uses plain Lua 5.1 instead of LuaJIT and can't start threads, so:
#  * `goto continue` loops are rewritten as repeat ... until true (Lua 5.1 has no goto)
#  * the ffi-based https and Discord libraries are replaced with stubs
#  * a pure-Lua `bit` library is added (LuaJIT has it built in)
#  * the asset loader thread runs on the main thread instead
#  * the window is a fixed 960x540 "tablet" layout (16:9, game in the middle, touch buttons at the
#    sides) that the page scales to fit the browser
import os, re, sys

G = sys.argv[1]


def rd(p):
    return open(os.path.join(G, p), encoding='utf-8').read()


def wr(p, s):
    open(os.path.join(G, p), 'w', encoding='utf-8').write(s)


# 1. goto continue -> repeat ... until true
for p in ['src/engine/ui/component.lua', 'src/engine/ui/sizing/fit.lua',
          'src/engine/game/debugsystem.lua', 'src/engine/menu/mainmenucontrols.lua']:
    lines = rd(p).split('\n')
    for i, line in enumerate(lines):
        if line.strip() == '::continue::':
            ind = len(line) - len(line.lstrip())
            # the loop header that owns this body: nearest earlier `for ... do` one level out
            for j in range(i - 1, -1, -1):
                l2 = lines[j]
                ind2 = len(l2) - len(l2.lstrip())
                if ind2 == ind - 4 and l2.strip().startswith('for ') and l2.rstrip().endswith(' do'):
                    lines[j] = l2.rstrip() + ' repeat'
                    break
            else:
                raise SystemExit('no loop header for ::continue:: in ' + p)
            lines[i] = line.replace('::continue::', 'until true')
    s = '\n'.join(lines).replace('goto continue', 'break')
    wr(p, s)

# 2. stubs for the ffi libraries
wr('src/lib/https.lua', 'HTTPS_AVAILABLE = false\nHTTPS_INFO = "Not available in the browser"\nreturn nil\n')
wr('src/lib/discordrpc.lua', '''DISCORD_RPC_AVAILABLE = false
local d = {}
for _, n in ipairs({ "initialize", "shutdown", "runCallbacks", "updatePresence", "clearPresence", "respond" }) do
    d[n] = function() end
end
return d
''')

# 3. pure-Lua bit library (only what Kristal uses, 32-bit unsigned)
wr('src/lib/bitpoly.lua', '''-- minimal LuaJIT-style bit library for Lua 5.1 (love.js)
local bit = {}
local function norm(a) a = a % 4294967296 if a < 0 then a = a + 4294967296 end return a end
local function op(a, b, f)
    a, b = norm(a), norm(b)
    local r, p = 0, 1
    for _ = 1, 32 do
        local x, y = a % 2, b % 2
        if f(x, y) then r = r + p end
        a, b, p = (a - x) / 2, (b - y) / 2, p * 2
    end
    return r
end
function bit.band(a, b, ...) local r = op(a, b, function(x, y) return x == 1 and y == 1 end) if ... then return bit.band(r, ...) end return r end
function bit.bor(a, b, ...) local r = op(a, b, function(x, y) return x == 1 or y == 1 end) if ... then return bit.bor(r, ...) end return r end
function bit.bxor(a, b) return op(a, b, function(x, y) return x ~= y end) end
function bit.bnot(a) return 4294967295 - norm(a) end
function bit.lshift(a, n) return norm(norm(a) * 2 ^ n) end
function bit.rshift(a, n) return math.floor(norm(a) / 2 ^ n) end
function bit.tobit(a) a = norm(a) if a >= 2147483648 then a = a - 4294967296 end return a end
return bit
''')
m = rd('main.lua')
m = ('-- love.js (browser) build: Lua 5.1 has no built-in bit library\n'
     'if not bit then local ok, b = pcall(require, "bit") bit = ok and b or require("src.lib.bitpoly") end\n'
     'package.loaded["bit"] = bit\n'
     'WEB_BUILD = love.system.getOS() == "Web"\n') + m
wr('main.lua', m)

# 4. loader thread -> main thread
lt = rd('src/engine/loadthread.lua')
start = lt.index('-- Thread loop\nwhile true do')
body = lt[start:]
lt = lt[:start] + '''-- Thread loop (or, in the browser, a pump the main thread calls every frame)
local function handle(msg)
    if msg == "verbose" then
        verbose = true
        return
    end
    local key = msg.key or 0
    local baseDir = msg.dir or ""
    local loader = msg.loader
    local paths = msg.paths or { "" }
    if type(msg.paths) == "string" then
        paths = { msg.paths }
    end
    if loader == "all" then
        for k, _ in pairs(loaders) do
            if k ~= "mods" then
                for _, path in ipairs(paths) do
                    loadPath(baseDir, k, path)
                end
            end
        end
    else
        for _, path in ipairs(paths) do
            loadPath(baseDir, loader, path)
        end
    end
    out_channel:push({ key = key, status = "finished", data = data })
    resetData()
end

if WEB_SYNC_LOADER then
    function pump()
        while in_channel:getCount() > 0 do
            local msg = in_channel:pop()
            if msg ~= "stop" then handle(msg) end
        end
    end
else
    while true do
        local msg = in_channel:demand()
        if msg == "stop" then break end
        handle(msg)
    end
end
'''
wr('src/engine/loadthread.lua', lt)

k = rd('src/kristal.lua')
old = '''    Kristal.Loader.thread = love.thread.newThread("src/engine/loadthread.lua")
    Kristal.Loader.thread:start()'''
new = '''    if WEB_BUILD then
        -- no threads in the browser: run the loader on the main thread
        local env = setmetatable({ WEB_SYNC_LOADER = true }, { __index = _G })
        local chunk = love.filesystem.load("src/engine/loadthread.lua")
        setfenv(chunk, env)
        chunk()
        Kristal.Loader.web_pump = env.pump
        Kristal.Loader.thread = { isRunning = function() return false end }
    else
        Kristal.Loader.thread = love.thread.newThread("src/engine/loadthread.lua")
        Kristal.Loader.thread:start()
    end'''
assert old in k
k = k.replace(old, new, 1)
old2 = '''    if Kristal.Loader.waiting > 0 then
        while Kristal.Loader.out_channel:getCount() > 0 do'''
new2 = '''    if Kristal.Loader.web_pump and Kristal.Loader.waiting > 0 then
        Kristal.Loader.web_pump()
    end
    if Kristal.Loader.waiting > 0 then
        while Kristal.Loader.out_channel:getCount() > 0 do'''
assert old2 in k
k = k.replace(old2, new2, 1)
wr('src/kristal.lua', k)

# 5. fixed 960x540 window with the tablet layout (the page scales the canvas to the screen)
m = rd('main.lua')
m = m.rstrip() + '''

if WEB_BUILD then
    Kristal.isForcedFullscreen = function() return true end
    local function fixed(w, h, props)
        props = props or {}
        props.fullscreen = false
        props.resizable = false
        return 960, 540, props
    end
    local um, sm = love.window.updateMode, love.window.setMode
    love.window.updateMode = function(w, h, props) return sm(fixed(w, h, props)) end
    love.window.setMode = function(w, h, props) return sm(fixed(w, h, props)) end
    love.window.setFullscreen = function() return true end
    -- frame rate in the browser console every 5 seconds (for checking speed on phones)
    local fps_t = 0
    local k_update = love.update
    love.update = function(dt)
        k_update(dt)
        fps_t = fps_t + dt
        if fps_t >= 5 then
            fps_t = 0
            print("FPS " .. love.timer.getFPS())
        end
    end
end
'''
wr('main.lua', m)

c = rd('conf.lua')
c = c.replace('t.version = "11.5"', 't.version = "11.4"')  # love.js is LÖVE 11.4 (avoids a version pop-up)
c = c.replace('t.window.width = 640', 't.window.width = 960').replace('t.window.height = 480', 't.window.height = 540')
wr('conf.lua', c)
print('patched', G)
