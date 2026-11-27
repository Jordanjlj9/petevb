-- Turn 8 attack, "Tighten your boots, things'll get ugly." (part 4, 17.5-33.6).
-- Red SOUL, a 228x228 box. A giant boot swings in from the top right and knocks the box crooked
-- (it settles 320 wide), then the leg comes down and the boot stamps along the bottom of the box,
-- tilting it with each stamp and sliding left and right. From the third stamp on, stars and
-- pellets rain from the top. The leg pulls back up, then the box closes.
local Stomp, super = Class(Wave)

local CX, CY = 321, 191

function Stomp:init()
    super.init(self)
    self.time = 13.6
    self:setArenaSize(228, 228)
    self:setArenaPosition(CX, CY)
end

function Stomp:onStart()
    local arena = Game.battle.arena
    Game.battle:addChild(ArenaSpin(CX, CY, 228))
    local pete = Game.battle.encounter.pete
    pete:setAnimation("dark_tapstart")
    self.pete = pete

    -- the boot: leg (two white lines down from the top), sole and spur
    local boot = self:spawnBullet("pete_stompboot", 560, -120)
    self.boot = boot

    self.timer:script(function(wait)
        wait(1.0)
        -- swings in from the top right, knocks the box around
        Assets.playSound("whip_throw_only")
        boot:slideTo(420, 120, 0.25, "out-quad")
        self.timer:tween(0.2, arena, { rotation = -0.5 }, "out-quad")
        wait(0.2)
        Assets.playSound("impact")
        Game.battle:shakeCamera(4)
        self.timer:tween(0.25, arena, { rotation = 0.25 }, "in-out-quad")
        wait(0.25)
        self.timer:tween(0.25, arena, { rotation = 0 }, "out-quad")
        arena:setSize(320, 228)
        boot:slideTo(SCREEN_WIDTH + 200, -200, 0.3, "in-quad")
        wait(0.55)

        -- the leg comes down: boot along the bottom right of the box
        local bottom = CY + 114
        boot:setPosition(400, -200)
        boot:slideTo(400, bottom - 22, 0.3, "in-quad")
        wait(0.3)
        local stamps = { 0.0, 2.2, 4.1, 5.1, 6.1, 8.0 }
        local xs = { 400, 400, 300, 340, 260, 330 }
        local t = 0
        for i, at in ipairs(stamps) do
            wait(math.max(0, at - t))
            t = at
            -- stamp: the box tips, a dust puff, and (from the third) a rain of stars
            boot:stamp()
            Assets.playSound("impact")
            Game.battle:shakeCamera(3)
            self.timer:tween(0.15, arena, { rotation = math.rad(4) }, "out-quad", function()
                self.timer:tween(0.45, arena, { rotation = 0 }, "in-out-quad")
            end)
            if i >= 2 then self:rain(i) end
            -- then the boot slides to its next spot
            local nx = xs[i + 1]
            if nx then
                self.timer:after(0.6, function() boot:slideTo(nx, boot.y, 0.6, "in-out-sine") end)
            end
        end
        wait(1.2)
        -- leg pulls back up
        boot:slideTo(boot.x, -260, 0.9, "in-quad")
        wait(1.4)
        Game.battle:addChild(ArenaSpin(CX, CY, 228, true))
    end)
end

--- Stars and pellets fall from the top of the box.
function Stomp:rain(n)
    local left = CX - 150
    for k = 1, 3 + (n % 2) do
        local x = left + MathUtils.random(10, 210)
        local star = (k % 2 == 1)
        self.timer:after(k * 0.08, function()
            self:spawnBullet("pete_pellet", x, CY - 150, MathUtils.random(-1, 1), MathUtils.random(2, 4), 0.25, star and "star" or nil)
        end)
    end
end

function Stomp:onEnd()
    local arena = Game.battle.arena
    if arena then arena.rotation = 0 end
    if self.pete then self.pete:setAnimation("idle") end
end

return Stomp
