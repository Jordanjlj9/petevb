-- Distract-turn attack "Let's make some noise!" Rebuilt from the recording (part 3, 127.9-138.0)
-- at 10 fps. Times below are recording times.
--   127.9  the box spins in (shield SOUL, full octagon); the party fades out
--   129.4  Pete slides off to the right
--   128.7-136.0  cartridges (green muzzle star at the back) swoop in big loops around the box and
--          then dive at the SOUL. White ones: block them with the shield. Green ones push through
--          the shield, or bounce straight back off the SOUL (130.0, 131.8, 134.4, 136.0)
--   138.0  the box spins away
local Noise, super = Class(Wave)

local T0 = 127.9
local function at(t) return t - T0 end
local CX, CY = 325, 188

-- each cartridge: green?, then the points of its swoop {recording time, x, y}; after the last
-- point it dives straight at the SOUL
local SWOOPS = {
    { true, { 128.7, 441, 288 }, { 128.8, 425, 302 }, { 128.9, 412, 318 }, { 129.1, 361, 312 }, { 129.2, 320, 289 },
        { 129.3, 269, 279 }, { 129.4, 190, 253 }, { 129.5, 119, 214 }, { 129.6, 124, 189 }, { 129.7, 188, 178 } },
    { false, { 130.2, 90, 345 }, { 130.3, 137, 325 }, { 130.4, 207, 323 }, { 130.5, 348, 294 }, { 130.6, 423, 321 },
        { 130.7, 484, 304 }, { 130.8, 513, 279 }, { 130.9, 526, 246 }, { 131.0, 495, 210 } },
    { true, { 131.05, 470, 150 }, { 131.2, 469, 101 }, { 131.3, 500, 54 }, { 131.4, 512, 30 }, { 131.5, 486, 37 },
        { 131.6, 440, 72 } },
    { false, { 132.0, 150, 350 }, { 132.2, 195, 319 }, { 132.3, 234, 266 } },
    { true, { 132.9, 470, 345 }, { 133.0, 462, 325 }, { 133.1, 478, 215 }, { 133.2, 460, 96 }, { 133.3, 490, 47 },
        { 133.4, 501, 26 }, { 133.5, 472, 47 }, { 133.6, 425, 98 }, { 133.7, 320, 115 }, { 133.8, 200, 157 },
        { 133.9, 146, 154 }, { 134.0, 128, 158 }, { 134.1, 153, 162 } },
    { false, { 134.3, 262, 110 }, { 134.4, 256, 93 }, { 134.5, 243, 75 }, { 134.6, 248, 61 }, { 134.7, 276, 66 },
        { 134.8, 314, 89 }, { 134.9, 379, 94 }, { 135.0, 462, 62 }, { 135.1, 500, 51 }, { 135.2, 530, 67 },
        { 135.3, 517, 108 }, { 135.4, 466, 159 } },
    { true, { 135.4, 440, 250 }, { 135.5, 409, 279 }, { 135.6, 380, 317 }, { 135.7, 352, 330 }, { 135.8, 340, 322 },
        { 135.9, 338, 312 } },
}

local function showParty(show)
    for _, b in ipairs(Game.battle.party) do
        b:fadeTo(show and 1 or 0, 0.2)
    end
end

function Noise:init()
    super.init(self)
    self.time = at(138.0) - 0.5
    self:setArenaSize(136, 136)
    self:setArenaPosition(CX, CY)
end

function Noise:onArenaEnter()
    self.clock = 0
    self.swoopers = {}
    local battle = Game.battle
    local spin = ArenaSpin(CX, CY, 136)
    spin.duration = 0.6
    battle:addChild(spin)
    self.timer:after(0.4, function() showParty(false) end)
    self.timer:after(at(136.9), function() self:smokeBurst() end)
    local pete = battle.encounter.pete
    self.pete = pete
    self.pete_home = pete and { pete.x, pete.y }
    if pete then pete:setAnimation("dark") end
    self.timer:after(at(129.4), function()
        if pete then
            pete:slideTo(pete.x + 220, pete.y, 0.15, "in-quad")
            self.timer:after(0.15, function() pete.visible = false end)
        end
    end)
    for _, sw in ipairs(self:swoops()) do
        local first = sw[2]
        self.timer:after(at(first[1]), function()
            local b = self:spawnBullet("pete_cartridge", first[2], first[3], 0, 0, sw[1])
            b.swoop = sw
            b.swoop_t = first[1]
            Assets.playSound("bigcut", 0.5)
            table.insert(self.swoopers, b)
        end)
    end
    return true
end

--- The swoops for this visit: the recording's the first time; when the attack comes round again
--- they're flipped left-right, then top-bottom (with the green and white ones swapped round),
--- then both.
function Noise:swoops()
    local round = PeteRound()
    if round == 0 then return SWOOPS end
    local kind = ((round - 1) % 3) + 1
    local fx, fy = kind ~= 2, kind ~= 1
    local out = {}
    for _, sw in ipairs(SWOOPS) do
        local green = sw[1]
        if kind == 2 then green = not green end
        local c = { green }
        for i = 2, #sw do
            local p = sw[i]
            c[i] = { p[1], fx and (2 * CX - p[2]) or p[2], fy and (2 * CY - p[3]) or p[3] }
        end
        table.insert(out, c)
    end
    return out
end

--- (136.9) the last cartridge goes off in the bottom-left corner: a big puff of smoke
--- ("badexplosion", matched in the recording) that drifts and fades by 137.8.
function Noise:smokeBurst()
    Assets.playSound("badexplosion")
    local puff = Object(0, 0)
    puff.layer = BATTLE_LAYERS["above_ui"]
    puff.t = 0
    local blobs = {}
    for i = 1, 14 do
        table.insert(blobs, { x = MathUtils.random(-20, 190), y = MathUtils.random(330, 500), r = MathUtils.random(26, 58) })
    end
    puff.update = function(o)
        Object.update(o)
        o.t = o.t + DT
        if o.t > 1.0 then o:remove() end
    end
    puff.draw = function(o)
        local k = math.min(1, o.t / 0.12)
        local a = o.t < 0.35 and 1 or math.max(0, 1 - (o.t - 0.35) / 0.6)
        love.graphics.setLineWidth(3)
        for _, b in ipairs(blobs) do
            local r = b.r * (0.6 + 0.4 * k + o.t * 0.25)
            Draw.setColor(0, 0, 0, a)
            love.graphics.circle("fill", b.x, b.y - o.t * 20, r + 3)
        end
        for _, b in ipairs(blobs) do
            local r = b.r * (0.6 + 0.4 * k + o.t * 0.25)
            local g = o.t < 0.3 and 1 or 0.75
            Draw.setColor(g, g, g, a)
            love.graphics.circle("fill", b.x, b.y - o.t * 20, r)
        end
        love.graphics.setLineWidth(1)
        Draw.setColor(1, 1, 1, 1)
    end
    Game.battle:addChild(puff)
end

function Noise:onStart()
    local arena = Game.battle.arena
    local cx, cy = arena:getCenter()
    Game.battle:swapSoul(ShieldSoul(cx, cy))
    Game.battle.soul:setPosition(cx, cy)
end

local function catmull(p0, p1, p2, p3, k)
    local k2, k3 = k * k, k * k * k
    return 0.5 * ((2 * p1) + (-p0 + p2) * k + (2 * p0 - 5 * p1 + 4 * p2 - p3) * k2 + (-p0 + 3 * p1 - 3 * p2 + p3) * k3)
end

function Noise:update()
    super.update(self)
    self.clock = (self.clock or 0) + DT
    local rec = T0 + self.clock
    for _, b in ipairs(self.swoopers or {}) do
        if b.swoop and not b:isRemoved() and not b.reflected and not b.pushing then
            local pts = b.swoop
            local n = #pts - 1
            local last = pts[#pts]
            if rec >= last[1] then
                -- dive straight at the SOUL
                b.swoop = nil
                local soul = Game.battle.soul
                local tx, ty = CX, CY
                if soul then tx, ty = soul.x, soul.y end
                local dir = math.atan2(ty - b.y, tx - b.x)
                b.x, b.y = last[2], last[3]
                b.physics.direction = dir
                b.physics.speed = 18
                b.rotation = dir + math.pi / 4
            else
                for i = 2, n do
                    local a, c = pts[i], pts[i + 1]
                    if rec >= a[1] and rec < c[1] then
                        local k = (rec - a[1]) / (c[1] - a[1])
                        local p0 = pts[math.max(2, i - 1)]
                        local p3 = pts[math.min(#pts, i + 2)]
                        local nx = catmull(p0[2], a[2], c[2], p3[2], k)
                        local ny = catmull(p0[3], a[3], c[3], p3[3], k)
                        local dx, dy = nx - b.x, ny - b.y
                        if dx * dx + dy * dy > 0.5 then b.rotation = math.atan2(dy, dx) + math.pi / 4 end
                        b.x, b.y = nx, ny
                        break
                    end
                end
            end
        end
    end
end

function Noise:onEnd()
    showParty(true)
    local arena = Game.battle.arena
    if arena then
        local cx, cy = arena:getCenter()
        Game.battle:addChild(ArenaSpin(cx, cy, 136, true))
    end
    local pete = self.pete
    if pete then
        pete.physics.move_target = nil
        if self.pete_home then pete:setPosition(self.pete_home[1], self.pete_home[2]) end
        pete.visible = true
        pete:setAnimation("idle")
    end
end

return Noise
