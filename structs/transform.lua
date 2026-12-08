local ffi = require("ffi")
ffi.cdef[[
    typedef struct {
        vec2 position;
        double rotation;
        vec2 scale;
    } transform
]]

local new

---@class transformlib The best transform library. Supports nice "parent transforms".
local transform = {}

---Create a completely new transform
---@param position vec2 The position component. Not copied into the transform
---@param rotation number The rotation component
---@param scale vec2 And the scale component. Also not copied.
---@return transform
function transform.new(position, rotation, scale)
    ---@class transform Hyperspeed transform
    ---@field position vec2 The position
    ---@field rotation number The rotation
    ---@field scale vec2 And the scale!!
    ---@field copy fun(self: transform): transform Returns a deep copy of self, meaning position and scale are also copied.
    ---@field unpack fun(self: transform): vec2, number, vec2 Returns self.position, self.rotation, self.scale.
    ---@field set fun(self: transform, other: transform) Sets self.position, self.rotation and self.scale to other.position(also set), other.rotation and other.scale(also set).
    local self = new(position, rotation, scale)
    return self
end
---<p>Create an identity transform.</p>
---An identity transform is a transform with position(0, 0), rotation(0) and scale(1, 1)
---@return transform
function transform.identity()
    return new(Vec2.new(), 0, Vec2.new(1, 1))
end

local transformmt = {}
transformmt.__index = transformmt
function transformmt.copy(self)
    return new(
        self.position:copy(),
        self.rotation,
        self.scale:copy()
    )
end
function transformmt.unpack(self)
    return self.position, self.rotation, self.scale
end
function transformmt.set(self, other)
    self.position:set(other.position)
    self.rotation = other.rotation
    self.scale:set(other.scale)
end
function transformmt.__tostring(a)
    return "transform{\n\tposition="..tostring(a.position).."\n\trotation="..a.rotation.."\n\tscale="..tostring(a.scale).."\n}"
end

new = ffi.metatype("transform", transformmt)
return transform