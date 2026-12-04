-- Tenna, for his textbox portraits in the weird route (cut from the video's textbox:
-- static / smile / eyes / yell). His sprite in the hall is part of the background.
local actor, super = Class(Actor, "tenna")

function actor:init()
    super.init(self)
    self.name = "Tenna"
    self.width = 20
    self.height = 30
    self.path = "weird/hall"
    self.default = "toriel_stand"
    self.portrait_path = "face/tenna"
    self.portrait_offset = { -2, 2 }
    -- (his talking sound cut from the video, looped while he types: Mod:onTextSound)
    self.voice = "tenna"
end

return actor
