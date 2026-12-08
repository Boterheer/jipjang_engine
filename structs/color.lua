local ffi = require("ffi")
ffi.cdef[[
    typedef struct {
        uint8_t r;
        uint8_t g;
        uint8_t b;
        uint8_t a;
    } color
]]

local new

---@class colorlib The best color library! Make sure to never use another one.
local color = {}

---Create a new color
---@param r integer
---@param g integer
---@param b integer
---@param a integer? Defaults to 255.
---@return color
function color.new(r, g, b, a)
    ---@class color Cool color class. RGBA(0-255)
    ---@field r integer The red channel!!
    ---@field g integer The green channel!!
    ---@field b integer The blue channel!!
    ---@field a integer The alpha channel!!
    ---@field copy fun(self: color): color Returns a copy of self.
    ---@field unpack fun(self: color): integer, integer, integer, integer Returns self.r, self.g, self.b, self.a.
    ---@field set fun(self: color, other: color) Sets self's rgba components to other's.
    local self = new(r, g, b, a or 255)
    return self
end
---Returns a white color.
---@return color
function color.white()
    return new(255, 255, 255, 255)
end
---Returns a red color.
---@return color
function color.red()
    return new(255, 0, 0, 255)
end
---Returns a green color.
---@return color
function color.green()
    return new(0, 255, 0, 255)
end
---Returns a blue color.
---@return color
function color.blue()
    return new(0, 0, 255, 255)
end

local colormt = {}
colormt.__index = colormt
function colormt.copy(self)
    return new(self.r, self.g, self.b, self.a)
end
function colormt.unpack(self)
    return self.r, self.g, self.b, self.a
end
function colormt.set(self, other)
    self.r, self.g, self.b, self.a = other.r, other.g, other.b, other.a
end
function colormt.__tostring(a)
    return "color{r="..a.r..",g="..a.g..",b="..a.b.."a="..a.a.."}"
end

new = ffi.metatype("color", colormt)
return color