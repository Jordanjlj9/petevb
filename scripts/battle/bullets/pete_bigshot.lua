-- The big green shell (ends "Lock and loaded" and "Ready. Aim. FIRE!", and a couple come in the
-- Grand Finale). It flies in fast from the edge.
--
-- Shield turned towards it: what the recording shows (part 2, 34.05-35.75, measured at 30 fps).
-- It hits the shield at full speed (30 px a frame), squeezes on another 6 px over three frames and
-- stops dead against it. It sits there 0.7 s, then starts to creep in (about 2 px a frame) while
-- the shield flickers grey and blue; the shield gives out (grey) and the shell slides the rest of
-- the way onto the SOUL (10 px a frame) and hits the whole party. The shield stays grey after.
-- [Z] does nothing while it's against the shield.
--
-- Shield turned away: it gets inside the shield's ring and slows right down as it closes on the
-- SOUL (about 0.6 s). Press [Z] while it's in there and it bursts into bits. Otherwise it hits
-- the whole party. It never bounces off the SOUL: it's too big to send back.
local BigShot, super = Class(Bullet)

-- (seconds after it first touches the shield) the push through, as measured
local SQUEEZE_END = 0.1   -- 3 frames at 2 px
local CREEP_START = 0.77  -- stood still until here
local GIVE_WAY = 1.13     -- crept 14 px; the shield's flickered grey/blue; now it's grey for good
-- how fast it closes on the SOUL once it's inside the ring with the shield turned away (px/frame)
local CRAWL_SPEED = 3

function BigShot:init(x, y)
    super.init(self, x, y, "bullets/green_bullet_1")
    self.bullet_shaped = true
    -- the only bullet [Z] works on (ShieldSoul:closestShell)
    self.is_big = true
    self:setScale(2)
    self.physics.direction = math.pi
    self.physics.speed = 0
    self.damage = 22
    self.is_green = true
    self.target = "ALL"
    self.collider = Hitbox(self, 7, 5, 61, 43)
    self.remove_offscreen = false
end

function BigShot:getTarget()
    return "ALL"
end

--- Distance from the SOUL to the shell's nose.
function BigShot:frontDist(soul)
    return MathUtils.dist(self.x, self.y, soul.x, soul.y) - (self.width / 2 - 7) * self.scale_x
end

function BigShot:update()
    local soul = Game.battle.soul
    if self.pushing then
        local t = self.push_time + DT
        self.push_time = t
        local step = 0
        if t < SQUEEZE_END then step = 2
        elseif t < CREEP_START then step = 0
        elseif t < GIVE_WAY then step = 1.2
        else step = 10 end
        step = step * DTMULT
        self.x = self.x + math.cos(self.push_dir) * step
        self.y = self.y + math.sin(self.push_dir) * step
    elseif not self.reflected and soul and soul.blocks and not self.dissolving then
        local front = self:frontDist(soul)
        if front <= soul.radius + 4 then
            if not self.inside and soul:blocks(self.x, self.y) and not (soul.broken_timer and soul.broken_timer > 0) then
                soul:greenPush(self)
                Game.battle:shakeCamera(2)
            else
                -- past the shield: it crawls the last stretch, which is when [Z] can burst it
                self.inside = true
                if self.physics.speed > CRAWL_SPEED then
                    self.physics.speed = CRAWL_SPEED
                end
            end
        end
    end
    super.update(self)
end

function BigShot:onCollide(soul)
    -- against the shield or not, it hits everyone and is gone
    super.onCollide(self, soul)
    self.collidable = false
    if self.pushing and soul.shieldGiveOut then soul:shieldGiveOut() end
    self.pushing = false
    self.physics.speed = 0
    self:fadeOutAndRemove(0.1)
end

--- [Z] right at the SOUL: pale flash, then it bursts into bits (frames from the ambush).
function BigShot:shatter()
    self.dissolving = true
    self:setSprite("bullets/green_bullet_2")
    Game.battle.timer:after(1 / 30, function()
        if self:isRemoved() then return end
        self.sprite:setAnimation({ "bullets/green_bullet", 1 / 20, false, frames = { 3, 4, 5, 6, 7 },
            callback = function() self:remove() end })
    end)
end

return BigShot
