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

function Draw_:onStart()
    local battle = Game.battle
    local soul = battle.soul
    soul:setColor(1, 1, 1)
    soul.sprite:setSprite("battle/soul_hat_green")
    soul.sprite:setScale(1.5)
    soul.sprite:setColor(1, 1, 1)
    self:setHatIcon(true)

    self.pete = battle.encounter.pete
    self.pete:setAnimation("dark_ready")
    self.cowboys = {}
    self.sign = nil

    self.timer:script(function(wait)
        wait(0.25)
        self:setBlack(false)
        for r, round in ipairs(ROUNDS) do
            self:lineUp(round.tops)
            self.pete:setAnimation("dark_ready")
            wait(round.draw)
            self:dropSign()
            self.pete:setAnimation("dark_draw")
            for _, c in ipairs(self.cowboys) do c.state = "aim" end
            -- the volley; the green shell may need a second try if it was dodged
            self.knocked = false
            local t = 0
            local shots = TableUtils.copy(round.shots)
            local green_from, retries = nil, 0
            while not self.knocked do
                t = t + DT
                for i = #shots, 1, -1 do
                    if t >= shots[i][1] then
                        local s = table.remove(shots, i)
                        self:fire(self.cowboys[s[2]], s[3])
                        if s[3] == "green" then green_from = s[2] end
                    end
                end
                -- missed the green one: fire another (up to 3)
                if green_from and self.shell and self.shell:isRemoved() and not self.knocked and retries < 3 then
                    retries = retries + 1
                    self.shell = nil
                    table.insert(shots, { t + 0.6, green_from, "green" })
                end
                if retries >= 3 and self.shell == nil and #shots == 0 then break end
                wait()
            end
            wait(1.33)
            if r < #ROUNDS then
                self:setBlack(true)
                self:clearRound()
                wait(0.47)
                self:setBlack(false)
            end
        end
        -- STRIKE, he raises his gun, done
        if self.sign then self.sign:setSprite("battle/sign_strike") self.sign:play(0.1, true) end
        Assets.playSound("impact")
        wait(1.1)
        self.pete:setAnimation("dark_gunup")
        wait(1.1)
        self:setFinished()
    end)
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
            c.physics.speed_x = 2 + i * 0.4
            c.physics.speed_y = -9 - (#self.cowboys - i) * 0.6
            c.physics.gravity = 0.45
            c.graphics.spin = 0.15
        end
        self.pete:setAnimation("dark_draw")
    end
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
    if self.pete then self.pete:setAnimation("idle") end
end

return Draw_
