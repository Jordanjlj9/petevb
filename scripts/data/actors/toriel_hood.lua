-- Toriel with her hood up, walking with Kris through Tenna's hall in the weird route (a follower).
-- Frames cut from the video: her walk to the right (mirrored for the left), and her front view
-- from the battle for walking down. Going up she keeps her side view (the video has no back view
-- of her with legs). Portraits and voice as in her textboxes.
local actor, super = Class(Actor, "toriel_hood")

function actor:init()
    super.init(self)
    self.name = "Toriel"
    self.width = 34
    self.height = 54
    self.hitbox = { 7, 42, 20, 12 }
    self.path = "weird/toriel_hood"
    self.default = "walk"
    self.voice = "toriel"
    self.portrait_path = "face/toriel_w"
    self.portrait_offset = { -8, -1 }
end

return actor
