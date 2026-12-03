-- Custom item for the Pete n VB set (a Chapter 3-style fan item; not in DELTARUNE).
local item, super = Class(HealItem, "haybar")

function item:init()
    super.init(self)

    self.name = "HayBar"
    self.type = "item"
    self.icon = nil

    self.heal_amount = 40

    self.effect = "Heals\nteam\n40HP"
    self.shop = ""
    self.description = "A granola bar pressed into a tiny\nhay bale. Heals 40 HP to the team."

    self.price = 90
    self.can_sell = true

    self.target = "party"
    self.usable_in = "all"
    self.result_item = nil
    self.instant = false

    self.bonuses = {}
    self.bonus_name = nil
    self.bonus_icon = nil
    self.can_equip = {}

    self.reactions = {
        susie = "Tastes like a barn.",
        ralsei = "Very... fibrous!",
        noelle = "Is this for horses?"
    }
end

return item
