-- Custom armor for the Pete n VB set (a Chapter 3-style fan item; not in DELTARUNE).
local item, super = Class(Item, "tinstar")

function item:init()
    super.init(self)

    self.name = "TinStar"
    self.type = "armor"
    self.icon = "ui/menu/icon/armor"

    self.effect = ""
    self.shop = "Sheriff's\nbadge"
    self.description = "A tin sheriff's badge from the prop box.\nThe back is just painted cardboard."

    self.price = 160
    self.can_sell = true

    self.target = "none"
    self.usable_in = "all"
    self.result_item = nil
    self.instant = false

    self.bonuses = {
        defense = 2,
        magic = 1,
    }
    self.bonus_name = "Deputized"
    self.bonus_icon = "ui/menu/icon/cowboy_hat"

    self.can_equip = {}

    self.reactions = {
        susie = "Sheriff Susie. Has a ring to it.",
        ralsei = "I'll keep the peace!",
        noelle = "It's... cardboard?",
    }
end

return item
