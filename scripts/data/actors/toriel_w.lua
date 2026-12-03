-- Toriel, for her textbox portraits in the weird route (cut from the video: "hood" up and
-- "plain" with it down). Her voice is in the scene's recording, so the textbox stays silent.
local actor, super = Class(Actor, "toriel_w")

function actor:init()
    super.init(self)
    self.name = "Toriel"
    self.width = 20
    self.height = 30
    self.path = "weird/talk"
    self.default = "toriel_front"
    self.portrait_path = "face/toriel_w"
    self.portrait_offset = { -8, -1 }
    self.voice = "silent"
end

return actor
