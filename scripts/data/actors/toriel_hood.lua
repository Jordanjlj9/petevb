-- Toriel with her hood up, walking with Kris through Tenna's hall in the weird route (a follower).
-- Frames cut from the video: her walk to the right (mirrored for the left), her front view from
-- the battle for walking down, and for walking up her hooded back from the dark scene over the hem
-- and feet of her front view (the video never shows her back down to the feet).
local actor, super = Class(Actor, "toriel_hood")

function actor:init()
    super.init(self)
    self.name = "Toriel"
    self.width = 34
    self.height = 54
    self.hitbox = { 7, 42, 20, 12 }
    self.path = "weird/toriel_hood"
    self.default = "walk"
    self.voice = "toriel_w"
    self.portrait_path = "face/toriel_w"
    self.portrait_offset = { -8, -1 }
end

return actor
