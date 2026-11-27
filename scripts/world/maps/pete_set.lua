-- Pete's studio set. Background is a single image layer (assets/sprites/backgrounds/pete_set.png),
-- currently a PLACEHOLDER. Replace that PNG with the real set art (640x480).
return {
  version = "1.5",
  luaversion = "5.1",
  tiledversion = "1.8.4",
  orientation = "orthogonal",
  renderorder = "right-down",
  width = 16,
  height = 12,
  tilewidth = 40,
  tileheight = 40,
  nextlayerid = 5,
  nextobjectid = 20,
  properties = {
    ["name"] = "Pete's Studio",
    ["music"] = ""
  },
  tilesets = {},
  layers = {
    {
      type = "imagelayer",
      image = "../../../assets/sprites/backgrounds/pete_set.png",
      id = 1,
      name = "background",
      visible = true,
      opacity = 1,
      offsetx = 0,
      offsety = 0,
      parallaxx = 1,
      parallaxy = 1,
      repeatx = false,
      repeaty = false,
      properties = {}
    },
    {
      type = "objectgroup",
      draworder = "topdown",
      id = 2,
      name = "collision",
      visible = true,
      opacity = 0.5,
      offsetx = 0,
      offsety = 0,
      parallaxx = 1,
      parallaxy = 1,
      properties = {},
      objects = {
        { id = 1, name = "", type = "", shape = "rectangle", x = 0, y = 0, width = 640, height = 80, rotation = 0, visible = true, properties = {} },
        { id = 2, name = "", type = "", shape = "rectangle", x = 0, y = 460, width = 640, height = 20, rotation = 0, visible = true, properties = {} },
        { id = 3, name = "", type = "", shape = "rectangle", x = 0, y = 80, width = 20, height = 380, rotation = 0, visible = true, properties = {} },
        { id = 4, name = "", type = "", shape = "rectangle", x = 620, y = 80, width = 20, height = 380, rotation = 0, visible = true, properties = {} }
      }
    },
    {
      type = "objectgroup",
      draworder = "topdown",
      id = 3,
      name = "objects",
      visible = true,
      opacity = 1,
      offsetx = 0,
      offsety = 0,
      parallaxx = 1,
      parallaxy = 1,
      properties = {},
      objects = {}
    },
    {
      type = "objectgroup",
      draworder = "topdown",
      id = 4,
      name = "markers",
      visible = true,
      opacity = 1,
      offsetx = 0,
      offsety = 0,
      parallaxx = 1,
      parallaxy = 1,
      properties = {},
      objects = {
        { id = 10, name = "spawn", type = "", shape = "point", x = 139, y = 208, width = 0, height = 0, rotation = 0, visible = true, properties = {} },
        { id = 11, name = "susie", type = "", shape = "point", x = 140, y = 300, width = 0, height = 0, rotation = 0, visible = true, properties = {} },
        { id = 12, name = "ralsei", type = "", shape = "point", x = 137, y = 385, width = 0, height = 0, rotation = 0, visible = true, properties = {} },
        { id = 13, name = "pete", type = "", shape = "point", x = 465, y = 302, width = 0, height = 0, rotation = 0, visible = true, properties = {} },
        { id = 14, name = "ralsei_off", type = "", shape = "point", x = 150, y = 420, width = 0, height = 0, rotation = 0, visible = true, properties = {} }
      }
    }
  }
}
