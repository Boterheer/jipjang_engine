Entity = {}

local lg = love.graphics

local ent_types = {
    {
        image = lg.newImage("assets/characters/jipjang_engine/player/small.png"),
        origin_x = 8, origin_y = 8,

        width = 14, height = 14,

        vx = -0.6
    }
}

local tile_entities = {}

function Entity.get_tile_occupied(id)
    return tile_entities[id]
end

local entities = {}
function Entity.summon(t_i, x, y, r, sx, sy, tile)
    local t = ent_types[t_i]
    ---@class entity: physics_obj
    ---@field tile_index number?
    ---@field type table
    ---@field x number
    ---@field y number
    ---@field rotation number
    ---@field sx number
    ---@field sy number
    ---@field vx number
    ---@field vy number
    ---@field destroy boolean
    local self = {
        tile_index = tile,

        type = t,
        x = x, y = y,
        rotation = r,
        sx = sx, sy = sy,

        width = t.width, height = t.height,

        vx = t.vx or 0, vy = t.vy or 0,

        destroy = false
    }
    entities[#entities+1] = self
    if tile then tile_entities[tile] = self end

    return self
end

---@param t_i number
---@return table
function Entity.get_type(t_i)
    return ent_types[t_i]
end

---@type physics_tick_data
local ent_physics_callbacks = {
    nudge_up = 0,
    nudge_down = 0,

    ---@param self entity
    pre_move_x = function(self, move)
        
    end,
    ---@param self entity
    pre_move_y = function(self, move)
        
    end,
    ---@param self entity
    collision_x = function(self, move, fix, rect)
        self.vx = math.abs(move)*math.sign(fix)
    end,
    ---@param self entity
    collision_y = function(self, move, fix, rect)
        self.vy = self.vy - 0.8
    end
}

---@param self entity
local function update_ent(self)
    self.vy = self.vy + 0.01

    ent_physics_callbacks.nudge_up, ent_physics_callbacks.nudge_down = 4, 2
    Physics_tick(self, ent_physics_callbacks)

    local _, h = Tile.get_size_world()
    if self.y > h+64 then self.destroy = true end

    local closest = math.huge
    local players = Player.get_players()
    for i = 1, #players do
        local player = players[i]
        local dist = math.abs(player.x-self.x)
        closest = math.min(closest, dist)
    end
    if closest > 240+16*8 then
        self.destroy = true
    end
end

function Entity.update()
    for i = #entities, 1, -1 do
        local self = entities[i]
        update_ent(self)
        if self.destroy then
            table.remove(entities, i)
            if self.tile_index then tile_entities[self.tile_index] = nil end
        end
    end
end

---@param self entity
local function draw_ent(self)
    local ent_type = self.type
    lg.draw(ent_type.image, self.x, self.y, self.rotation, self.sx, self.sy, ent_type.origin_x, ent_type.origin_y)
end

function Entity.draw()
    for i = 1, #entities do
        draw_ent(entities[i])
    end
end

function Entity.clear()
    entities = {}
    tile_entities = {}
end