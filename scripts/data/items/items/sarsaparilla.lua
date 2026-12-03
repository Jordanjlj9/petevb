-- Custom item for the Pete n VB set (a Chapter 3-style fan item; not in DELTARUNE).
local item, super = Class(HealItem, "sarsaparilla")

function item:init()
    super.init(self)

    self.name = "Sarsaparilla"
    self.type = "item"
    self.icon = nil

    self.heal_amount = 130

    self.effect = "Heals\n130HP"
    self.shop = ""
    self.description = "A frothy frontier root drink, served\nin a dusty bottle. Heals 130 HP."

    self.price = 140
    self.can_sell = true

    self.target = "ally"
    self.usable_in = "all"
    self.result_item = nil
    self.instant = false

    self.bonuses = {}
    self.bonus_name = nil
    self.bonus_icon = nil
    self.can_equip = {}

    self.reactions = {
        susie = "Now THAT's a drink.",
        ralsei = "Yee... haw? Oh, sorry!",
        noelle = "It's like root beer!"
    }
end

return item
