-- A cartridge that flies a path traced from the recording, frame by frame, in real time (so it
-- keeps to the music). Used by the Grand Finale's stage (r4):
--
--   "gold": the spent gold casing one of the revolvers at the edges kicks out when it fires. It
--           pops up out of the gun, arcs over the top of the box, comes down the far side and
--           dives in level with the SOUL from that side (127.33-128.53). The shield stops it.
--   "swoop": the star cartridge that whizzes round and round the box, spinning (130.17-133.33).
--           White, it dives at the SOUL now and then: face the shield at it or it hits. Green,
--           it bounces off the box like a ball and can't hurt you.
--
-- The path is a list of { recording time, x, y [, "w"/"g"] } points; `t0` is the recording time
-- the bullet is spawned at, `mirror` flips it left to right.
local PathCart, super = Class(Bullet)

---@param kind string "gold" or "swoop"
---@param path table
---@param t0 number recording time of the first point (= now)
function PathCart:init(kind, path, mirror, contacts)
    local p = path[1]
    local x = mirror and (SCREEN_WIDTH - p[2]) or p[2]
    super.init(self, x, p[3], kind == "gold" and "bullets/pete_bullet_yellow" or "bullets/noise_cart_white")
    self.kind = kind
    self.path = path
    self.mirror = mirror
    self.contacts = contacts or {}
    self.contact_i = 1
    self.t = path[1][1]
    self:setScale(2)
    self.damage = 18
    self.remove_offscreen = false
    self.collidable = false
    self.ghost_t = 0
    if kind == "gold" then
        self.bullet_shaped = true
        -- (it comes out of the gun dull and catches the light a moment later)
        self:setColor(0.45, 0.35, 0.2)
        self.collider = CircleCollider(self, self.width / 2, self.height / 2, 5)
    else
        self.sprite:play(0.08, true)
        self.collider = CircleCollider(self, self.width / 2, self.height / 2, 9)
        -- the star is ahead of it up and right as it comes in; it spins anticlockwise ~2 turns a second
        self.star_angle = -0.58
        self.green = false
    end
end

--- Where the path puts it at recording time t (and the colour of that stretch).
function PathCart:sample(t)
    local path = self.path
    local n = #path
    if t <= path[1][1] then return path[1][2], path[1][3], path[1][4] end
    for i = 1, n - 1 do
        local a, b = path[i], path[i + 1]
        if t <= b[1] then
            local k = (t - a[1]) / (b[1] - a[1])
            -- smooth (Catmull-Rom) between the traced points
            local p0 = path[math.max(1, i - 1)]
            local p3 = path[math.min(n, i + 2)]
            local function cr(v0, v1, v2, v3)
                return 0.5 * ((2 * v1) + (-v0 + v2) * k + (2 * v0 - 5 * v1 + 4 * v2 - v3) * k * k
                    + (-v0 + 3 * v1 - 3 * v2 + v3) * k * k * k)
            end
            return cr(p0[2], a[2], b[2], p3[2]), cr(p0[3], a[3], b[3], p3[3]), a[4]
        end
    end
    return nil
end

function PathCart:update()
    self.t = self.t + DT
    local soul = Game.battle.soul
    if not self.free then
        local x, y, col = self:sample(self.t)
        if x then
            if self.mirror then x = SCREEN_WIDTH - x end
            local dx, dy = x - self.x, y - self.y
            if dx * dx + dy * dy > 0.01 then self.dir = math.atan2(dy, dx) end
            self.vx, self.vy = dx / math.max(DT, 1 / 120), dy / math.max(DT, 1 / 120)
            self.x, self.y = x, y
            if col then self:setGreen(col == "g") end
        else
            -- off the end of the path: carry straight on
            self.free = true
            if self.kind == "gold" then
                -- level with the SOUL, straight at it (~300 px a second, like the recording)
                local d = (self.x < (soul and soul.x or SCREEN_WIDTH / 2)) and 0 or math.pi
                self.dir = d
                self.vx, self.vy = math.cos(d) * 300, 0
                self.collidable = true
            end
        end
    end
    if self.free then
        self.x = self.x + self.vx * DT
        self.y = self.y + self.vy * DT
        if self.kind == "swoop" then self.vy = self.vy + 900 * DT end
    end

    if self.kind == "gold" then
        -- the round tip leads (the art has it on the left)
        if self.dir then self.rotation = self.dir + math.pi end
        local r, g, b = self:getColor()
        if r < 1 then self:setColor(math.min(1, r + DT * 8), math.min(1, g + DT * 8), math.min(1, b + DT * 8)) end
        if self.free and soul and soul.blocks then
            local d = MathUtils.dist(self.x, self.y, soul.x, soul.y)
            if d <= soul.radius + 6 and soul:blocks(self.x, self.y) then
                soul:onBlock()
                self:remove()
                return
            end
        end
    else
        self.star_angle = self.star_angle - 12.4 * DT
        self.rotation = self.star_angle + math.pi / 4
        self:checkContacts(soul)
        -- grey afterimages trail behind it
        self.ghost_t = self.ghost_t - DT
        if self.ghost_t <= 0 then
            self.ghost_t = 1 / 30
            local ghost = Sprite(self.green and "bullets/noise_cart_green_1" or "bullets/noise_cart_white_1", self.x, self.y)
            ghost:setOrigin(0.5, 0.5)
            ghost:setScale(2)
            ghost.rotation = self.rotation
            ghost:setColor(0.45, 0.45, 0.45)
            ghost.alpha = 0.55
            ghost.layer = self.layer - 0.01
            Game.battle:addChild(ghost)
            ghost:fadeOutAndRemove(0.12)
        end
    end
    super.update(self)
    if self.free and (self.y > SCREEN_HEIGHT + 60 or self.x < -80 or self.x > SCREEN_WIDTH + 80) then
        self:remove()
    end
end

function PathCart:setGreen(green)
    if green == self.green then return end
    self.green = green
    self.sprite:setSprite(green and "bullets/noise_cart_green" or "bullets/noise_cart_white")
    self.sprite:play(0.08, true)
end

--- The moments it reaches the box. White: the shield has to face it, or it hits. Green: it just
--- bounces off.
function PathCart:checkContacts(soul)
    local c = self.contacts[self.contact_i]
    if not c or self.t < c then return end
    self.contact_i = self.contact_i + 1
    if not soul then return end
    if self.green then
        Assets.playSound("bell", 0.5, 1.2)
        soul.pulse = 0.2
        return
    end
    if soul.blocks and soul:blocks(self.x, self.y) then
        soul:onBlock()
    else
        -- it got past the shield
        if not Game:hasInvulnerability() then self:onDamage(soul) end
    end
end

-- (it only ever hurts at the moments it reaches the box, see checkContacts)
function PathCart:onCollide(soul)
    if self.kind == "gold" then super.onCollide(self, soul) end
end

return PathCart
