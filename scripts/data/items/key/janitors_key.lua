local item, super = Class(Item, "janitors_key")

function item:init()
    super.init(self)

    self.name = "Janitor's Key"
    self.type = "key"
    self.description = "A janitor's key. It might open\nsome random lock."
    self.check = "Opens a random lock."
    self.usable_in = "world"
end

function item:onWorldUse()
    Game.world:showText("* (Not here.)")
    return false
end

return item
