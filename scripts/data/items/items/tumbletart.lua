-- Custom item for the Pete n VB set (a Chapter 3-style fan item; not in DELTARUNE).
local item, super = Class(HealItem, "tumbletart")

function item:init()
    super.init(self)

    self.name = "TumbleTart"
    self.type = "item"
    self.icon = nil

    self.heal_amount = 90

    self.effect = "Heals\n90HP"
    self.shop = ""
    self.description = "A tart that won't stop rolling off\nthe plate. Catch it! Heals 90 HP."

    self.price = 100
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
        susie = "Got it! ...Mostly.",
        ralsei = "Wait, come back!",
        noelle = "It rolled away..."
    }
end

return item
