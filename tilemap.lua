---@type tileset[]
local tilesets = {}

---@alias tile_solid
---| "none"
---| "full"
---| "semi"

---@alias tile_shape
---| "block"
---| "slope_l"
---| "slope_r"
---| "gentleslope_bottom_l"
---| "gentleslope_bottom_r"
---| "gentleslope_top_l"
---| "gentleslope_top_r"
---| "ud_slope_l"
---| "ud_slope_r"
---| "ud_gentleslope_bottom_l"
---| "ud_gentleslope_bottom_r"
---| "ud_gentleslope_top_l"
---| "ud_gentleslope_top_r"
---| "slab"
---| "slab_top"
---| "vslab_l"
---| "vslab_r"
---| "stairs_l"
---| "stairs_r"
---| "ud_stairs_l"
---| "ud_stairs_r"

---@class special_tile_data
---@field include string[]
---@field override_image userdata?
---@field override_quad userdata?
---@field shape tile_shape?
---@field solid tile_solid?
---@field friction number?

---@class tileset_data
---@field name string
---@field image_path string
---@field tile_size number
---@field tile_gap number
---@field exclude_tiles string[]
---@field special_tiles special_tile_data[]

local lg = love.graphics

---@param data tileset_data
local function add_tileset(data)
    ---@class tileset
    ---@field [number] tiletype
    ---@field name string
    ---@field image userdata
    ---@field tile_size number
    ---@field index number
    local self = {}

    local img = lg.newImage(data.image_path)
    local img_w, img_h = img:getDimensions()
    local tile_step = data.tile_size+data.tile_gap
    local r_x, r_y = img_w/tile_step, img_h/tile_step

    local tileset_cases = {}
    for i = 1, #data.special_tiles do
        local case = data.special_tiles[i]
        for j = 1, #case.include do
            tileset_cases[case.include[j]] = case
        end
    end

    local excluded = {}
    for i = 1, #data.exclude_tiles do
        excluded[data.exclude_tiles[i]] = true
    end

    for y = 1, r_y do
        for x = 1, r_x do
            local str = (x-1)..","..(y-1)
            if not excluded[str] then
                local q = lg.newQuad((x-1)*tile_step, (y-1)*tile_step, data.tile_size, data.tile_size, img_w, img_h)
                ---@class tiletype
                ---@field override_image userdata?
                ---@field layer number
                ---@field set tileset
                ---@field index number
                ---@field quad userdata
                ---@field shape tile_shape
                ---@field solid tile_solid
                ---@field friction number
                local tile = {}
                local case = tileset_cases[str] or {}
                tile.layer = case.layer or 2
                tile.set = self
                tile.index = #self+1
                tile.quad = q
                tile.shape = case.shape or "block"
                tile.solid = case.solid or "full"
                tile.friction = case.friction or 1
                self[tile.index] = tile
            end
        end
    end

    self.name = data.name
    self.image = img
    self.tile_size = data.tile_size
    self.index = #tilesets+1
    tilesets[self.index] = self
end

---@class entity_tileset_data
---@field name string
---@field tiles number[]

---@param data entity_tileset_data
local function add_entity_tileset(data)
    local self = {}

    for i = 1, #data.tiles do
        local t_i = data.tiles[i]
        local ent_type = Entity.get_type(t_i)

        local tile = {}
        tile.layer = 5
        tile.set = self
        tile.index = #self+1
        tile.override_image = ent_type.image
        tile.quad = lg.newQuad(0, 0, 16, 16, 18, 18)
        tile.shape = "block"
        tile.solid = "none"
        tile.friction = 1
        self[tile.index] = tile
    end

    self.name = data.name
    self.tile_size = 16
    self.index = #tilesets+1
    tilesets[self.index] = self
end

add_tileset({
    name = "Jipjang Engine Default",
    image_path = "assets/tilesets/jipjang_engine/tiles.png",
    tile_size = 16,
    tile_gap = 2,
    exclude_tiles = {
        "3,0", "4,0", "5,0", "6,0", "7,0",
        "2,3", "3,3", "7,3",
        "4,4", "5,4", "6,4", "7,4",
        "4,5", "5,5", "6,5", "7,5"
    },
    special_tiles = {
        {
            include = {"0,0"},
            solid = "none"
        },

        {
            include = {"6,3"},
            layer = 1
        },

        {
            include = {"0,2"},
            shape = "slope_r"
        },
        {
            include = {"1,2"},
            shape = "slope_l"
        },
        {
            include = {"0,3"},
            shape = "ud_slope_r"
        },
        {
            include = {"1,3"},
            shape = "ud_slope_l"
        },

        {
            include = {"0,4"},
            shape = "gentleslope_bottom_r"
        },
        {
            include = {"1,4"},
            shape = "gentleslope_top_r"
        },
        {
            include = {"2,4"},
            shape = "gentleslope_top_l"
        },
        {
            include = {"3,4"},
            shape = "gentleslope_bottom_l"
        },
        {
            include = {"0,5"},
            shape = "ud_gentleslope_bottom_r"
        },
        {
            include = {"1,5"},
            shape = "ud_gentleslope_top_r"
        },
        {
            include = {"2,5"},
            shape = "ud_gentleslope_top_l"
        },
        {
            include = {"3,5"},
            shape = "ud_gentleslope_bottom_l"
        },

        {
            include = {"4,1"},
            shape = "slab"
        },
        {
            include = {"5,1"},
            shape = "slab_top"
        },
        {
            include = {"6,1", "6,2"},
            shape = "vslab_r"
        },
        {
            include = {"7,1", "7,2"},
            shape = "vslab_l"
        },

        {
            include = {"4,2"},
            shape = "stairs_r"
        },
        {
            include = {"5,2"},
            shape = "stairs_l"
        },
        {
            include = {"4,3"},
            shape = "ud_stairs_r"
        },
        {
            include = {"5,3"},
            shape = "ud_stairs_l"
        }
    }
})
add_tileset({
    name = "Jipjang Engine x32",
    image_path = "assets/tilesets/jipjang_engine/tilesx32.png",
    tile_size = 32,
    tile_gap = 2,
    exclude_tiles = {},
    special_tiles = {

    }
})
add_entity_tileset({
    name = "Jipjang Engine Entities",
    tiles = {
        1
    }
})

Tile = {}

---@type tiletype[]
local tiles = {}
local width, height

Tile.layers = {
    water = 0,
    background = 1,
    middleground = 2,
    foreground = 3,
    tracks = 4,
    entities = 5
}

---@param w number
---@param h number
function Tile.clear(w, h)
    tiles = {}
    width, height = w, h
    for _ = 1, width*height*2 do
        tiles[#tiles+1] = tilesets[1][1]
    end
    for _ = 1, width do
        tiles[#tiles+1] = tilesets[1][2]
    end
    for _ = 1, height-2 do
        tiles[#tiles+1] = tilesets[1][2]
        for _ = 1, width-2 do
            tiles[#tiles+1] = tilesets[1][1]
        end
        tiles[#tiles+1] = tilesets[1][2]
    end
    for _ = 1, width do
        tiles[#tiles+1] = tilesets[1][2]
    end
    for _ = 1, width*height*3 do
        tiles[#tiles+1] = tilesets[1][1]
    end
end
---@param i number
---@return tileset
function Tile.get_tileset(i)
    return tilesets[i]
end
local function get_index_at(x, y, l)
    if x < 0 then return -1 end
    if x > width-1 then return -1 end
    if y < 0 then return -1 end
    if y > height-1 then return -1 end
    return 1+x%width+y*width + l*width*height
end
---@param x number
---@param y number
---@param l number
---@param type tiletype
function Tile.set_tile(x, y, l, type)
    if x < 0 then return end
    if x > width-1 then return end
    if y < 0 then return end
    if y > height-1 then return end
    tiles[get_index_at(x, y, l)] = type
end
---@param x number
---@param y number
---@param l number
---@return tiletype
function Tile.get_tile(x, y, l)
    return tiles[get_index_at(x, y, l)] or tilesets[1][1]
end
---@param x number
---@param y number
---@return number, number
function Tile.to_world(x, y)
    return x*16, y*16
end
---@param x number
---@param y number
---@return number, number
function Tile.to_tile(x, y)
    return math.floor((x+8)/16), math.floor((y+8)/16)
end

function Tile.draw()
    local screen_width, screen_height = 480+32, 270+32

    local tl_x, tl_y = Tile.to_tile(Camera.x-screen_width/2, Camera.y-screen_height/2)

    local t_screen_width, t_screen_height = math.ceil(screen_width/16), math.ceil(screen_height/16)
    for l = 1, 6 do
        for y = 1, t_screen_height do
            for x = 1, t_screen_width do
                local t_real_x, t_real_y = x+tl_x-1, y+tl_y-1
                local t = tiles[get_index_at(t_real_x, t_real_y, l)]
                if t then
                    local ts = t.set
                    local q_size = ts.tile_size
                    lg.draw(t.override_image or ts.image, t.quad, t_real_x*16, t_real_y*16, 0, 16/q_size, 16/q_size, q_size/2, q_size/2)
                end
            end
        end
    end
end

---@return number, number
function Tile.get_size()
    return width, height
end

---@return number, number
function Tile.get_size_world()
    return width*16, height*16
end

---@return string
function Tile.save_string()
    local str = ""
    for i = 1, #tiles do
        local t = tiles[i]
        local t_i, set_i = t.index, t.set.index
        str = str..t_i..","..set_i..","
    end
    str = string.sub(str, 1, #str-1)
    return str
end
---@param str string
function Tile.load_string(str)
    local lua_code = "return{"..str.."}"
    local func = load(lua_code)
    ---@diagnostic disable-next-line: need-check-nil
    local t = func()
    tiles = {}
    for i = 1, #t, 2 do
        local tile_i, set_i = t[i], t[i+1]
        tiles[#tiles+1] = tilesets[set_i][tile_i]
    end
end