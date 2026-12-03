-- Custom item for the Pete n VB set (a Chapter 3-style fan item; not in DELTARUNE).
local item, super = Class(HealItem, "cactuscola")

function item:init()
    super.init(self)

    self.name = "CactusCola"
    self.type = "item"
    self.icon = nil

    self.heal_amount = 70

    self.effect = "Heals\n70HP"
    self.shop = ""
    self.description = "A fizzy green soda from the set's\nvending cactus. Heals 70 HP."

    self.price = 60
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
        susie = "Ow. It's spiky.",
        ralsei = "Prickly... but refreshing!",
        noelle = "It's poking my tongue..."
    }
end

return item
