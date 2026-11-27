local item, super = Class(Item, "cartoon_voicebox")

function item:init()
    super.init(self)

    self.name = "CartoonVoicebox"
    self.type = "key"
    self.description = "Pete's voicebox. It still crackles\nlike an old cartoon."
    self.check = "Pete n VB's voice."
    self.usable_in = "world"
end

function item:onWorldUse()
    Game.world:showText("* (It crackles quietly.)")
    return false
end

return item
