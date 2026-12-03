-- Custom item for the Pete n VB set (a Chapter 3-style fan item; not in DELTARUNE).
local item, super = Class(TensionItem, "bullseyebon")

function item:init()
    super.init(self)

    self.name = "BullseyeBon"
    self.type = "item"
    self.icon = nil

    self.effect = "Raises\nTP\n30%"
    self.shop = ""
    self.description = "A red and white target-shaped candy.\nHit the center! Raises TP by 30%."

    self.tp_amount = 30

    self.price = 80
    self.can_sell = true

    self.target = "party"
    self.usable_in = "all"
    self.result_item = nil
    self.instant = true

    self.bonuses = {}
    self.bonus_name = nil
    self.bonus_icon = nil
    self.can_equip = {}

    self.reactions = {}
end

return item
