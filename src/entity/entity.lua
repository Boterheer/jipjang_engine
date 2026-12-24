Entity = {}

local lg = love.graphics

local ent_types = {
    block_anim = {
        width = 16,
        height = 16,
        gravity = 0.02
    },

    {
        image = lg.newImage("assets/characters/jipjang_engine/player/small.png"),
        origin_x = 8, origin_y = 8,

        animated = { speed = 0, lg.newQuad(0, 0, 16, 16, 18, 18) },

        width = 14, height = 14
    },
    {
        image = lg.newImage("assets/entities/enemies/sma4/goomba.png"),
        origin_x = 8, origin_y = 8,

        animated = {
            speed = 0.03,
            lg.newQuad(0, 0, 16, 16, 36+18, 18),
            lg.newQuad(18, 0, 16, 16, 36+18, 18)
        },
        death_quad = lg.newQuad(18*2, 0, 16, 16, 36+18, 18),
        death_ox = 8, death_oy = 8,

        width = 14, height = 14
    }
}

local tile_entities = {}

function Entity.get_tile_occupied(id)
    return tile_entities[id]
end

---@alias entity_horizontal_move_type
---| "none"
---| "walk"

---@alias entity_vertical_move_type
---| "none"
---| "jump"

local entities = {}
function Entity.summon(t_i, x, y, r, sx, sy, tile)
    local t = ent_types[t_i]
    ---@class entity: physics_obj
    ---@field block_type number?
    ---@field block_x number?
    ---@field block_y number?
    ---@field tile_index number?
    ---@field type_index number
    ---@field type table
    ---@field x number
    ---@field y number
    ---@field rotation number
    ---@field sx number
    ---@field sy number
    ---@field vx number
    ---@field vy number
    ---@field facing number
    ---@field gravity number
    ---@field horizontal_move_type entity_horizontal_move_type
    ---@field horizontal_move_speed number
    ---@field friction number
    ---@field vertical_move_type entity_vertical_move_type
    ---@field vertical_move_speed number
    ---@field slope_physics boolean
    ---@field stompable boolean
    ---@field destroy boolean
    ---@field respawn boolean
    local self = {
        tile_index = tile,

        type_index = t_i,
        type = t,
        x = x, y = y,
        rotation = r,
        sx = sx, sy = sy,

        width = t.width, height = t.height,

        vx = t.vx or 0, vy = t.vy or 0,

        facing = t.facing or -1,
        gravity = t.gravity or 0.01,

        horizontal_move_type = t.horizontal_move_type or "walk",
        horizontal_move_speed = t.horizontal_move_speed or 0.2,
        friction = t.friction or 0.05,

        vertical_move_type = t.vertical_move_type or "none",
        vertical_move_speed = t.vertical_move_speed or 0.6,

        slope_physics = t.slope_physics or false,

        stompable = (t.stompable ~= nil) and t.stompable or true,

        destroy = false, respawn = true
    }
    if Tile.tile_content(tile) then return self end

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
    slope_physics = false,

    ---@param self entity
    pre_move_x = function(self, move)
        
    end,
    ---@param self entity
    pre_move_y = function(self, move)
        
    end,
    ---@param self entity
    collision_x = function(self, move, fix, rect)
        self.facing = math.sign(fix)
    end,
    ---@param self entity
    collision_y = function(self, move, fix, rect, slope)
        if fix < 0 then
            if self.vx > 0 then self.vx = math.max(self.vx-self.friction, 0) end
            if self.vx < 0 then self.vx = math.min(self.vx+self.friction, 0) end

            if self.vertical_move_type == "jump" then
                self.vy = self.vy-self.vertical_move_speed
            end
        end
    end
}

---@param self entity
local function update_ent(self)
    if self.type_index == "block_anim" then
        self.vy = self.vy + self.gravity
        self.y = self.y + self.vy
        if self.y > self.block_y*16 then
            self.destroy = true
            Tile.set_tile(self.block_x, self.block_y, 2, self.block_type)
        end
        return
    end

    self.vy = self.vy + self.gravity

    if self.horizontal_move_type == "walk" then
        self.vx = self.facing*self.horizontal_move_speed
    end

    ent_physics_callbacks.nudge_up, ent_physics_callbacks.nudge_down = 4, 2
    ent_physics_callbacks.slope_physics = self.slope_physics
    Physics_tick(self, ent_physics_callbacks)

    local ents = Entity.get_entities()
    for i = 1, #ents do
        local ent = ents[i]
        if (ent ~= self) and Aabb(self, ent) then
            if ent.type_index == "block_anim" then
                Entity.trip(self)
            else
                local dx = math.sign(self.x-ent.x)
                if dx == 0 then dx = 1 end
                self.facing = dx
                ent.facing = -dx
            end
        end
    end

    local bound = Tile.get_lower_bound()
    if self.y > bound then self.destroy = true end

    if math.abs(self.x-Camera.x) > 240+16*8 then
        self.destroy = true
    end
end

---@param self entity
function Entity.stomp(self)
    self.destroy = true
    self.respawn = false
    local e_type = self.type
    if e_type.death_quad then
        Emit_particle({
            image = e_type.image,
            quad = e_type.death_quad,
            ox = e_type.death_ox, oy = e_type.death_oy,
            lifetime = 80
        }, self.x, self.y, self.rotation, self.sx, self.sy)
    end
end
local t_dir = 0.5
---@param self entity
function Entity.trip(self)
    self.destroy = true
    self.respawn = false
    local e_type = self.type
    local q = e_type.trip_quad or e_type.animated[1]
    t_dir = -t_dir
    Emit_particle({
        image = e_type.image,
        quad = q,
        ox = e_type.origin_x, oy = e_type.origin_y,

        gravity = 0.02, rotate = 0.12*t_dir,
        vx = t_dir, vy = -1.4
    }, self.x, self.y, self.rotation, self.sx, self.sy)
end

function Entity.update()
    for i = #entities, 1, -1 do
        local self = entities[i]
        update_ent(self)
        if self.destroy then
            table.remove(entities, i)
            if self.respawn and self.tile_index then tile_entities[self.tile_index] = nil end
        end
    end
end

---@param self entity
local function draw_ent(self)
    if self.type_index == "block_anim" then
        local t_type = self.block_type
        Tile.draw_tile(t_type, self.x, self.y)
        return
    end

    local ent_type = self.type
    local anim = ent_type.animated
    if anim then
        local frame = (Time*anim.speed)%#anim
        lg.draw(ent_type.image, anim[math.floor(frame)+1], self.x, self.y, self.rotation, self.sx, self.sy, ent_type.origin_x, ent_type.origin_y)
    else
        lg.draw(ent_type.image, self.x, self.y, self.rotation, self.sx, self.sy, ent_type.origin_x, ent_type.origin_y)
    end
end

function Entity.draw()
    for i = 1, #entities do
        draw_ent(entities[i])
    end
end

function Entity.clear()
    t_dir = 0.5
    entities = {}
    tile_entities = {}
end
---@return entity[]
function Entity.get_entities()
    return entities
end