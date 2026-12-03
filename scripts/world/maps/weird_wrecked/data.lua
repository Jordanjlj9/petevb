-- Weird route, part 3: Tenna's hall after the fire, walkable. The backdrop is the wrecked hall
-- stitched from the video (assets/sprites/weird/hall/wrecked.png, 860x419 native px, drawn at 2x,
-- with Pete still waiting on the stage); everything here is in those native px, doubled. Kris
-- walks in from the left; past the middle of the hall Pete speaks up (weird_part3.pete).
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
    width = 172, height = 84, tilewidth = 10, tileheight = 10,
    nextlayerid = 6, nextobjectid = 100,
    properties = { ["name"] = "Tenna's Hall?" },
    tilesets = {},
    layers = {
        {
            type = "imagelayer", image = "../../../../assets/sprites/weird/hall/wrecked.png",
            id = 1, name = "background", visible = true, opacity = 1, offsetx = 0, offsety = 0,
            parallaxx = 1, parallaxy = 1, repeatx = false, repeaty = false,
            properties = { scalex = 2, scaley = 2 },
        },
        layer(2, "collision", {
            obj("", 0, 0, 552, 266),        -- the back of the hall
            obj("", 552, 0, 18, 200),       -- the stage's left side
            obj("", 570, 0, 290, 118),      -- the back of the stage
            obj("", 635, 185, 225, 63),     -- the front of the stage
            obj("", 666, 240, 36, 16),      -- Tenna's broken screen
            obj("", 826, 228, 34, 72),      -- the speaker on the right
            obj("", 0, 392, 860, 27),       -- the tables along the front
            obj("", 0, 296, 70, 22),        -- velvet ropes at the entrance
            obj("", 0, 366, 70, 26),
            obj("", -20, 0, 20, 419),
            obj("", 860, 0, 20, 419),
        }),
        layer(3, "objects", {
            obj("script", 552, 188, 308, 204, { cutscene = "weird_part3.pete" }),
            look(272, 254, 60, 16, "* The cloche is dented.\n* Whatever was under it is gone."),
            look(366, 254, 38, 16, "* The water cooler.\n* It isn't fizzing anymore."),
            look(406, 254, 40, 16, "* The trash can has been knocked\nover.", "* Burnt pages of a script spill\nout of it."),
            look(446, 254, 46, 16, "* The huge speaker.\n* It's completely silent."),
            look(0, 386, 860, 10, "* Silver lids, scattered and\nscorched."),
        }),
        layer(4, "markers", {
            obj("spawn", 15, 354, 0, 0),
        }),
    },
}
