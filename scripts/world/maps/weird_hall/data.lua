-- Weird route, part 1: Tenna's studio hall, walkable. The backdrop is the hall stitched from the
-- video (assets/sprites/weird/hall/bg.png, 865x430 native px, drawn at 2x); everything below is
-- written in those native px and doubled. Kris (and Toriel behind) walk in from the left along
-- the red carpet; Tenna's camera stand is part of the backdrop; the stairs on the right lead up
-- onto the stage, where stepping on starts Mimiquin's entrance (weird_intro.stage).
local S = 2
local nid = 0
local function obj(name, x, y, w, h, props)
    nid = nid + 1
    return { id = nid, name = name, type = "", shape = "rectangle", x = x * S, y = y * S,
        width = w * S, height = h * S, rotation = 0, visible = true, properties = props or {} }
end
local function layer(id, name, objects)
    return { type = "objectgroup", draworder = "topdown", id = id, name = name, visible = true,
        opacity = 1, offsetx = 0, offsety = 0, parallaxx = 1, parallaxy = 1, properties = {},
        objects = objects }
end
local function look(x, y, w, h, ...)
    local p = {}
    for i, t in ipairs({ ... }) do p["text" .. i] = t end
    return obj("interactable", x, y, w, h, p)
end

return {
    version = "1.5", luaversion = "5.1", tiledversion = "1.8.4",
    orientation = "orthogonal", renderorder = "right-down",
    width = 173, height = 86, tilewidth = 10, tileheight = 10,
    nextlayerid = 6, nextobjectid = 100,
    properties = { ["name"] = "Tenna's Hall" },
    tilesets = {},
    layers = {
        {
            type = "imagelayer", image = "../../../../assets/sprites/weird/hall/bg.png",
            id = 1, name = "background", visible = true, opacity = 1, offsetx = 0, offsety = 0,
            parallaxx = 1, parallaxy = 1, repeatx = false, repeaty = false,
            properties = { scalex = 2, scaley = 2 },
        },
        layer(2, "collision", {
            obj("", 0, 0, 557, 275),        -- the back of the hall: tables, chairs, the wall
            obj("", 557, 0, 15, 262),       -- the stage's left side, left of the stairs
            obj("", 572, 0, 293, 128),      -- the back of the stage (curtains)
            obj("", 680, 126, 46, 20),      -- the amp on the stage
            obj("", 848, 128, 17, 72),      -- the right curtain on the stage
            obj("", 640, 200, 225, 52),     -- the front of the stage, right of the stairs
            obj("", 812, 230, 53, 72),      -- the speaker on the floor on the right
            obj("", 693, 322, 28, 18),      -- Tenna's stand
            obj("", 0, 394, 865, 36),       -- the tables along the front
            obj("", 0, 296, 70, 24),        -- velvet ropes at the entrance
            obj("", 0, 368, 70, 26),
            obj("", -20, 0, 20, 430),       -- the edges
            obj("", 865, 0, 20, 430),
        }),
        layer(3, "objects", {
            -- (Tenna calls out once you're half way down the hall)
            obj("script", 430, 262, 40, 132, { cutscene = "weird_intro.greet" }),
            -- stepping onto the stage
            obj("script", 572, 128, 276, 64, { cutscene = "weird_intro.stage" }),
            obj("interactable", 690, 314, 34, 28, { cutscene = "weird_intro.tenna" }),
            look(272, 262, 60, 16, "* A silver cloche on the snack\ntable.", "* It's for the stars.\n* Hands off until after the show."),
            look(366, 262, 38, 16, "* A water cooler.\n* The water is fizzing like TV\nstatic."),
            look(406, 262, 32, 16, "* A trash can full of crumpled\nscripts."),
            look(440, 262, 50, 16, "* A huge speaker.\n* It's humming very quietly."),
            look(0, 388, 865, 10, "* Snacks under silver lids.\n* They're for after the show."),
            look(678, 136, 50, 14, "* An amp, turned all the way up."),
        }),
        layer(4, "markers", {
            obj("spawn", 30, 352, 0, 0),
        }),
    },
}
