---@class hitboxlib The hitbox library. Summon hitboxes anywhere you'd like!
local hitbox = {}

local hitboxmt = {}
hitboxmt.__index = hitboxmt

local world = {}
local hash_size = 128
local in_hash = {}

---Summon a new hitbox.
---@param position vec2
---@param size vec2
---@return hitbox
function hitbox.new(position, size)
    ---@class hitbox A hitbox. Check collisions with anything! Axis-Aligned Bounding-Box.
    ---@field position vec2 The position of this hitbox.
    ---@field size vec2 The size of this hitbox.
    ---@field get_bounds fun(self: hitbox): AABB Returns the bounds of this hitbox.
    ---@field destroy fun(self: hitbox) Destroys this hitbox.
    ---@field clear_hash fun(self: hitbox) Removes this hitbox from the spatial hash.
    ---@field update_hash fun(self: hitbox) Updates this hitbox's position in the spatial hash.
    ---@field get_collisions fun(self: hitbox): hitbox[] Returns a list of hitboxes that touch this hitbox.
    ---@field update_get_collisions fun(self: hitbox): hitbox[] Updates the hash before returning a list of hitboxes that touch this hitbox.
    local self = setmetatable({}, hitboxmt)

    self.position = position:copy()
    self.size = size:copy()

    in_hash[self] = {}
    self:update_hash()

    return self
end

function hitboxmt.get_bounds(self)
    return AABB.xywh(self.position, self.size)
end
function hitboxmt.destroy(self)
    self:clear_hash()
    in_hash[self] = nil
end
function hitboxmt.clear_hash(self)
    local quads = in_hash[self] or error("Attempted to clear hash of a destroyed hitbox")
    for i = #quads, 1, -1 do
        local quad = quads[i]
        local list = world[quad]
        for j = #list, 1, -1 do
            if list[j] == self then
                table.remove(list, j)
            end
        end
        table.remove(quads, i)
    end
end
function hitboxmt.update_hash(self)
    self:clear_hash()
    local h_width, h_height = self.size.x/2, self.size.y/2
    local tlx, tly = self.position.x-h_width, self.position.y-h_height
    local brx, bry = tlx+self.size.x, tly+self.size.y
    local cell_tlx, cell_tly = math.floor(tlx/hash_size), math.floor(tly/hash_size)
    local cell_brx, cell_bry = math.ceil(brx/hash_size), math.ceil(bry/hash_size)
    local hash = in_hash[self] or error("Attempted to update hash of a destroyed hitbox")
    for y = cell_tly, cell_bry do
        for x = cell_tlx, cell_brx do
            local str = Vec2.string(x, y)
            local c = world[str] or {}
            c[#c+1] = self
            world[str] = c
            hash[#hash+1] = str
        end
    end
end
function hitboxmt.get_collisions(self)
    local bounds = self:get_bounds()
    local checked = {}
    local result = {}
    local hash = in_hash[self]
    for i = 1, #hash do
        local key = hash[i]
        local cell = world[key]
        for j = 1, #cell do
            local box = cell[j]
            if (box == self) or checked[box] then goto continue end
            local o_bounds = box:get_bounds()
            if bounds:intersects_rect(o_bounds) then result[#result+1] = box end
            checked[box] = true
            ::continue::
        end
    end
    return result
end
function hitboxmt.update_get_collisions(self)
    self:update_hash()
    return self:get_collisions()
end

return hitbox