-- Weird route: the dark Kris is left in after Toriel goes (video 232-243). Nothing but black;
-- the door that forms to his right (weird_part3.void) is the way on. Kris's feet stay on the
-- video's line (spawn), the door's threshold is the trigger.
local nid = 0
local function obj(name, x, y, w, h, props)
    nid = nid + 1
    return { id = nid, name = name, type = "", shape = "rectangle", x = x, y = y, width = w,
        height = h, rotation = 0, visible = true, properties = props or {} }
end
local function layer(id, name, objects)
    return { type = "objectgroup", draworder = "topdown", id = id, name = name, visible = true,
        opacity = 1, offsetx = 0, offsety = 0, parallaxx = 1, parallaxy = 1, properties = {},
        objects = objects }
end

return {
    version = "1.5", luaversion = "5.1", tiledversion = "1.8.4",
    orientation = "orthogonal", renderorder = "right-down",
    width = 200, height = 64, tilewidth = 10, tileheight = 10,
    nextlayerid = 5, nextobjectid = 50,
    properties = { ["name"] = "???" },
    tilesets = {},
    layers = {
        layer(1, "collision", {
            obj("", 0, 0, 2000, 420),
            obj("", 0, 540, 2000, 100),
            obj("", 0, 0, 560, 640),
            obj("", 1300, 0, 700, 640),
        }),
        layer(2, "objects", {
            obj("script", 1040, 430, 80, 100, { cutscene = "weird_part3.door", once = false }),
        }),
        layer(3, "markers", {
            obj("spawn", 800, 480, 0, 0),
        }),
    },
}
