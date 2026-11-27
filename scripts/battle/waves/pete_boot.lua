-- Turn 2 attack, "There's something on your face... IT'S MY BOOT!" (fight video ~1:06-1:18).
-- A boot swings down on a chain, flings pellets, drops to the bottom of the box,
-- and a long white creature climbs out of it and lunges at the SOUL. Pellets rain at the end.
local BootWave, super = Class(Wave)

function BootWave:init()
    super.init(self)
    self.time = 9
    self:setArenaSize(142, 142)
end

function BootWave:onStart()
    local arena = Game.battle.arena
    local cx, cy = arena:getCenter()
    local top, bottom = arena:getTop(), arena:getBottom()

    Game.battle:addChild(ArenaSpin(cx, cy, 142))
    for _, pete in ipairs(self:getAttackers()) do
        pete:setAnimation("dark")
        Game.battle:addChild(PopText("Swing!!", pete.x - 120, pete.y - 170, { 0.6, 0.6, 0.6 }, 18, 0.9, 0.2))
    end

    -- The boot (decoration; the dangerous parts are the pellets and the creature)
    local boot = Sprite("bullets/boot_side", cx, -60)
    boot:setOrigin(0.5, 0.5)
    boot:setScale(2)
    boot.layer = BATTLE_LAYERS["above_bullets"]
    Game.battle:addChild(boot)
    self.boot = boot
    local chain_len = 0

    self.timer:script(function(wait)
        -- Swing down on the chain into the box
        boot:slideTo(cx, cy, 0.6, "out-quad")
        wait(0.8)
        Assets.playSound("whip_throw_only")
        for i = -2, 2 do
            if i ~= 0 then
                self:spawnBullet("pete_pellet", cx + i * 10, cy - 20, i * 2.2, -9, 0.7)
            end
        end
        wait(0.7)
        -- Drop to the bottom edge of the box
        boot:slideTo(cx, bottom + 6, 0.25, "in-quad")
        wait(0.3)
        Assets.playSound("impact")
        Game.battle:shakeCamera(3)
        wait(0.3)
        -- The creature climbs out
        local noodle = self:spawnBullet("pete_noodle", cx, bottom - 10)
        noodle.target_top = top - 140
        Assets.playSound("whip_hard")
        wait(1.2)
        -- Head swoops down toward the SOUL, then pulls back
        local soul = Game.battle.soul
        local sway_to = soul and (soul.x - cx) or 0
        self.timer:tween(0.5, noodle, { sway = MathUtils.clamp(sway_to, -55, 55) }, "in-out-quad")
        noodle.target_top = (soul and soul.y or cy) - 10
        wait(1.3)
        noodle.target_top = top - 140
        self.timer:tween(0.4, noodle, { sway = 0 })
        wait(0.6)
        noodle.target_top = bottom
        wait(0.6)
        noodle:remove()
        -- Pellets burst out of the boot and rain down
        Assets.playSound("whip_throw_only")
        for i = 1, 7 do
            self:spawnBullet("pete_pellet", cx + MathUtils.random(-8, 8), bottom - 10,
                MathUtils.random(-4, 4), MathUtils.random(-14, -10), 0.6)
        end
        wait(0.6)
        for i = 1, 8 do
            self:spawnBullet("pete_pellet", MathUtils.random(arena:getLeft() + 8, arena:getRight() - 8), top - 60,
                0, MathUtils.random(3, 5), 0.15)
            wait(0.18)
        end
    end)
end

function BootWave:onEnd()
    if self.boot then self.boot:remove() end
    local arena = Game.battle.arena
    if arena then
        local cx, cy = arena:getCenter()
        Game.battle:addChild(ArenaSpin(cx, cy, 142, true))
    end
    local pete = Game.battle.encounter.pete
    if pete then pete:setAnimation("idle") end
end

return BootWave
