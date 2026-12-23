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

local lg = love.graphics

Tile = {}

---@type tiletype[]
local tiletypes = {}

---@class tiletype_data
---@field image userdata
---@field quad_x number
---@field quad_y number
---@field layer number?
---@field loads_entity number?
---@field quad_width number?
---@field quad_height number?
---@field scale_x number?
---@field scale_y number?
---@field shape tile_shape?
---@field solid tile_solid?
---@field friction number?

---@param data tiletype_data
local function push_tiletype(data)
    ---@class tiletype
    ---@field index number
    ---@field image userdata
    ---@field quad userdata
    ---@field layer number
    ---@field loads_entity number?
    ---@field quad_width number
    ---@field quad_height number
    ---@field scale_x number
    ---@field scale_y number
    ---@field shape tile_shape
    ---@field solid tile_solid
    ---@field friction number
    local self = {
        index = #tiletypes+1,
        image = data.image,
        quad = lg.newQuad(data.quad_x, data.quad_y, data.quad_width or 16, data.quad_height or 16, data.image),
        layer = data.layer or 2,
        loads_entity = data.loads_entity,
        quad_width = data.quad_width or 16,
        quad_height = data.quad_height or 16,
        scale_x = data.scale_x or 1,
        scale_y = data.scale_y or 1,
        shape = data.shape or "block",
        solid = data.solid or "full",
        friction = data.friction or 1
    }

    tiletypes[self.index] = self
end

require("load_tiles")(push_tiletype)

---@type number[]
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
        tiles[#tiles+1] = 1
    end
    for _ = 1, width do
        tiles[#tiles+1] = 2
    end
    for _ = 1, height-2 do
        tiles[#tiles+1] = 2
        for _ = 1, width-2 do
            tiles[#tiles+1] = 1
        end
        tiles[#tiles+1] = 2
    end
    for _ = 1, width do
        tiles[#tiles+1] = 2
    end
    for _ = 1, width*height*3 do
        tiles[#tiles+1] = 1
    end
end
---@param i number
---@return tiletype
function Tile.get_tiletype(i)
    return tiletypes[i]
end
---@return number
function Tile.get_tiletype_amount()
    return #tiletypes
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
---@return number
function Tile.to_id(x, y, l)
    return get_index_at(x, y, l)
end
---@param x number
---@param y number
---@param l number
---@param type number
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
---@return number
function Tile.get_tile(x, y, l)
    return tiles[get_index_at(x, y, l)] or 1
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
    local max_layer = Is_in_editor() and 5 or 4
    for l = 0, max_layer do
        for y = 1, t_screen_height do
            for x = 1, t_screen_width do
                local t_real_x, t_real_y = x+tl_x-1, y+tl_y-1
                local t = tiles[get_index_at(t_real_x, t_real_y, l)]
                if t then
                    local t_type = tiletypes[t]
                    lg.draw(t_type.image, t_type.quad, t_real_x*16, t_real_y*16, 0, t_type.scale_x, t_type.scale_y, t_type.quad_width/2, t_type.quad_height/2)
                end
            end
        end
    end
end

local entities = {}
function Tile.load_entity_rows()
    for y = 1, height do
        for x = 1, width do
            local idx = get_index_at(x, y, 5)
            local t = tiles[idx]
            if t and t ~= 1 then
                local row = entities[x] or {}
                row[#row+1] = {ent = tiletypes[t].loads_entity, tile = idx, x = x*16, y = y*16}
                entities[x] = row
            end
        end
    end

end

---@param x number
---@return {ent: number, tile: number, x: number, y: number}[]?
function Tile.get_entity_row(x)
    return entities[x]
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
        str = str..t..","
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
    for i = 1, #t do
        local tile_i = t[i]
        tiles[#tiles+1] = tile_i
    end
end