-- Distract-turn attack "I'm a-givin' ya one second to draw a gun!" (part 3, 174.6-196.3), rebuilt
-- from the recording at 30 fps:
--  * the whole screen goes black for half a second, then a small box on the left with the green
--    cowboy-hat SOUL (Kris's HP icon gets the hat too); Pete in his dark ready stance behind a
--    white cut-out cowboy
--  * the "DRAW!" sign drops in on its chains; Pete and the cowboys draw. The cowboys fire white
--    shots (dodge them) and one fires a big GREEN shell: let it hit the SOUL and it bounces straight
--    back and knocks the whole tower over
--  * black again between rounds: 1 cowboy, then a tower of 3, then a tower of 6
--  * after the last one the sign turns into "STRIKE" and Pete raises his gun
local Draw_, super = Class(Wave)

local BOX_X, BOX_Y, BOX_SIZE = 158, 189, 136
local COWBOY_X = 349 -- top-left of every cut-out (2x)
local ROUNDS = {
    -- tops of the cut-outs (lowest one is drawn in front); seconds after the round starts that
    -- DRAW! drops; shots after DRAW!: {delay, cowboy, kind}
    { tops = { 112 }, draw = 3.3, shots = { { 0.37, 1, "green" } } },
    { tops = { 47, 101, 155 }, draw = 3.43,
      shots = { { 0.33, 1, "white" }, { 0.43, 2, "white" }, { 0.53, 3, "white" }, { 0.63, 2, "green" } } },
    { tops = { -76, -22, 32, 86, 140, 194 }, draw = 3.4,
      shots = { { 0.2, 1, "white" }, { 0.3, 2, "white" }, { 0.4, 3, "white" }, { 0.5, 4, "white" },
                { 0.6, 5, "white" }, { 0.7, 6, "white" }, { 0.8, 5, "green" } } },
}

function Draw_:init()
    super.init(self)
    self.time = -1
    self:setArenaSize(BOX_SIZE, BOX_SIZE)
    self:setArenaPosition(BOX_X, BOX_Y)
    -- black over everything (UI too) right away, so the box never visibly grows in
    self.black = Rectangle(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
    self.black:setColor(0, 0, 0)
    self.black.layer = BATTLE_LAYERS["top"] + 10
    Game.battle:addChild(self.black)
end

function Draw_:setBlack(on)
    self.black.visible = on
end

-- Fixed timeline (recording times, the speech bubble closes at 174.55 = Kristal's DEFENDINGBEGIN):
-- black 174.55-175.1; rounds start 175.1, 181.2, 187.7; DRAW! drops 178.4, 184.5, 191.0; black
-- between rounds 180.8-181.2 and 187.2-187.7; STRIKE 193.9, gun up 195.0, over at 196.3.
local T0 = 174.55
local ROUND_AT = { { 175.1, 178.4, 180.8 }, { 181.2, 184.5, 187.2 }, { 187.7, 191.0, nil } }
-- Pete stands further right for this attack (his gun hand reaches x 447 when he aims)
local PETE_DX = 122

function Draw_:onStart() end

function Draw_:onArenaEnter()
    local battle = Game.battle
    local soul = battle.soul
    if soul then
        soul:setColor(1, 1, 1)
        soul.sprite:setSprite("battle/soul_hat_green")
        soul.sprite:setScale(1.5)
        soul.sprite:setColor(1, 1, 1)
    end
    self:setHatIcon(true)

    self.pete = battle.encounter.pete
    self.pete_home = { self.pete.x, self.pete.y }
    self.pete.x = self.pete.x + PETE_DX
    self.pete:setAnimation("dark_ready")
    -- the music cuts out with the screen (174.55); each round opens on a showdown sting
    battle.encounter:stopMusic()
    self.cowboys = {}
    self.sign = nil
    self.clock = 0
    -- the party is already gone when the screen comes back from black
    for _, b in ipairs(battle.party) do b.alpha = 0 end
    for _, c in ipairs(battle.children) do
        if c.party_fade then c.party_fade = 0 end
    end

    self.timer:script(function(wait)
        local function untilT(r) while self.clock < r - T0 do wait() end end
        for r, round in ipairs(ROUNDS) do
            local times = ROUND_AT[r]
            -- the showdown sting (cut from the recording: 174.8, 181.0, 187.45)
            untilT(times[1] - 0.27)
            Assets.playSound("petevb_showdown")
            untilT(times[1])
            self:setBlack(false)
            self:lineUp(round.tops)
            self.pete:setAnimation("dark_ready")
            untilT(times[2])
            self:dropSign()
            for _, c in ipairs(self.cowboys) do c.state = "aim" end
            -- (DRAW! + 0.3) he draws and aims, as fast as the cut-outs
            self.timer:after(0.3, function() self.pete:setAnimation("dark_aim") end)
            -- the volley; the green shell gets another try if it was dodged (while there's time)
            self.knocked = false
            local t = 0
            local shots = TableUtils.copy(round.shots)
            local green_from = nil
            local stop = times[3] and (times[3] - T0 - 0.8) or (193.9 - T0 - 0.5)
            while not self.knocked and self.clock < stop do
                t = t + DT
                for i = #shots, 1, -1 do
                    if t >= shots[i][1] then
                        local sh = table.remove(shots, i)
                        self:fire(self.cowboys[sh[2]], sh[3])
                        if sh[3] == "green" then green_from = sh[2] end
                    end
                end
                if green_from and self.shell and self.shell:isRemoved() and not self.knocked then
                    self.shell = nil
                    table.insert(shots, { t + 0.6, green_from, "green" })
                end
                wait()
            end
            if times[3] then
                untilT(times[3])
                self:setBlack(true)
                self:clearRound()
            end
        end
        -- STRIKE (193.9); he fires one last shot (194.8), puts the gun up, the battle theme
        -- comes back (194.9, from 68.8 s) and the sign goes back up
        untilT(193.9)
        if self.sign then self.sign:setSprite("battle/sign_strike") self.sign:play(0.1, true) end
        Assets.playSound("impact")
        self.pete:setAnimation("dark_aim")
        untilT(194.8)
        self:muzzleFlash()
        Assets.playSound("bigcut", 0.8)
        untilT(194.9)
        Game.battle.encounter:resumeBattleMusic(68.8)
        -- back on his usual spot with the gun up
        if self.pete_home then self.pete:setPosition(self.pete_home[1], self.pete_home[2]) end
        self.pete:setAnimation("dark_gunup")
        untilT(195.2)
        if self.sign then self.sign:slideTo(self.sign.x, -110, 0.15, "in-quad") end
        untilT(196.3)
        self:setFinished()
    end)
    return true
end

--- The cut-out cowboys for a round (lowest one drawn in front).
function Draw_:lineUp(tops)
    self.cowboys = {}
    for i, y in ipairs(tops) do
        local c = Sprite("bullets/clone_1", COWBOY_X, y)
        c:setScale(2)
        c:setAnimation({ "bullets/clone", 1 / 10, true, frames = { 1, 2, 3, 4, 5, 6, 7, 8, 9 } })
        c.layer = BATTLE_LAYERS["below_bullets"] + i * 0.01
        c.state = "idle"
        Game.battle:addChild(c)
        table.insert(self.cowboys, c)
    end
end

function Draw_:clearRound()
    for _, c in ipairs(self.cowboys) do c:remove() end
    self.cowboys = {}
    if self.sign then self.sign:remove() self.sign = nil end
    self.pete:setAnimation("dark_ready")
end

function Draw_:dropSign()
    local sign = Sprite("battle/sign_draw", 269, -98)
    sign:setScale(2)
    sign:play(0.1, true)
    sign.layer = BATTLE_LAYERS["above_bullets"]
    Game.battle:addChild(sign)
    sign:slideTo(269, -2, 0.27, "out-quad")
    Assets.playSound("locker")
    self.sign = sign
end

--- One cowboy fires: white shot (dodge it) or the big green shell (let it hit you).
function Draw_:fire(c, kind)
    if not c or c.state == "knocked" then return end
    local mx, my = c.x + 20, c.y + 86
    local soul = Game.battle.soul
    local dir = MathUtils.angle(mx, my, soul.x, soul.y)
    if kind == "green" then
        c:setAnimation({ "bullets/clone", 1 / 20, false, frames = { 17, 18, 19, 20, 21 } })
        local shell = self:spawnBullet("pete_drawshell", mx - 30, my, dir, 12)
        shell.wave = self
        self.shell = shell
        Assets.playSound("bigcut")
    else
        c:setAnimation({ "bullets/clone", 1 / 20, false, frames = { 12, 13, 14, 15, 16 } })
        local b = self:spawnBullet("pete_shot", mx - 10, my, dir, 10, "white")
        b.destroy_on_hit = false
        Assets.playSound("bigcut", 0.5)
    end
    c.state = "fired"
end

--- The green shell bounced off the SOUL: a green flash on the SOUL.
function Draw_:onShellBounce(shell)
    local soul = Game.battle.soul
    local ring = Sprite("battle/soul_hat_green", soul.x, soul.y)
    ring:setOrigin(0.5, 0.5)
    ring:setScale(1.5)
    ring:setColor(0.2, 0.6, 0.2)
    ring.layer = BATTLE_LAYERS["soul"] - 1
    Game.battle:addChild(ring)
    ring:slideTo(soul.x, soul.y, 0.15)
    self.timer:tween(0.15, ring, { scale_x = 2.1, scale_y = 2.1, alpha = 0 }, "linear", function() ring:remove() end)
end

function Draw_:update()
    super.update(self)
    self.clock = (self.clock or 0) + DT
    -- the bounced shell reaches the cut-outs: they all go flying
    local s = self.shell
    if s and not s:isRemoved() and s.reflected and not self.knocked and s.x >= 400 then
        self.knocked = true
        s:burst()
        Game.battle:shakeCamera(3)
        Assets.playSound("damage")
        for i, c in ipairs(self.cowboys) do
            c.state = "knocked"
            c:setAnimation({ "bullets/clone", 0.08, true, frames = { 22, 23 } })
            if #self.cowboys == 1 then
                -- the lone cut-out flips up over Pete and comes down off the bottom right
                -- (recording 179.6-180.5)
                c.physics.speed_x = 5
                c.physics.speed_y = -16
                c.physics.gravity = 1.4
            else
                -- the towers fly up and off the top of the screen (186.0-186.6, 192.6-193.2)
                c.physics.speed_x = 3 + i * 0.4
                c.physics.speed_y = -14 - (#self.cowboys - i) * 0.8
                c.physics.gravity = 0.15
            end
            c.graphics.spin = 0.15
        end
    end
end

--- His last shot (194.8): a white streak out of the barrel.
function Draw_:muzzleFlash()
    local pete = self.pete
    local x, y = pete.x - 6, pete.y - 76
    local streak = Rectangle(x - 40, y, 40, 3)
    streak:setColor(1, 1, 1)
    streak.layer = BATTLE_LAYERS["above_bullets"]
    Game.battle:addChild(streak)
    self.timer:tween(0.15, streak, { x = x - 120, alpha = 0 }, "linear", function() streak:remove() end)
end

function Draw_:setHatIcon(on)
    local ui = Game.battle.battle_ui
    local box = ui and ui.action_boxes and ui.action_boxes[1]
    if not box then return end
    if on then
        box:setHeadIcon("head_cowboy")
        box.head_sprite:setOriginExact(4, 4)
    else
        box:resetHeadIcon()
        box.head_sprite:setOriginExact(0, 0)
    end
end

function Draw_:onEnd()
    self:setHatIcon(false)
    if self.black then self.black:remove() end
    for _, c in ipairs(self.cowboys or {}) do c:remove() end
    if self.sign then self.sign:remove() end
    local soul = Game.battle.soul
    if soul and soul.sprite then
        soul.sprite:setSprite("player/heart_dodge")
        soul.sprite:setScale(1)
    end
    local arena = Game.battle.arena
    if arena then
        local cx, cy = arena:getCenter()
        Game.battle:addChild(ArenaSpin(cx, cy, BOX_SIZE, true))
    end
    if self.pete then
        if self.pete_home then self.pete:setPosition(self.pete_home[1], self.pete_home[2]) end
        self.pete:setAnimation("idle")
    end
end

return Draw_
