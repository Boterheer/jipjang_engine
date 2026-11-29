local ffi = require("ffi")
ffi.cdef[[
    typedef struct {
        double x;
        double y;
    } vec2
]]

local new ---The real c type

---@class vec2lib The really cool vec2 library! Pretty fast as well. I love lua.
local vec2 = {}

---Create a new vec2. No Z component because this is a vector2.
---@param x number? The X component. Defaults to 0
---@param y number? The Y component. Defaults to 0
---@return vec2
function vec2.new(x, y)
    ---@class vec2 Super fast vector2. Supports +-*/ because you need those. Also supports % and ^ cuz why not.
    ---@field x number The x component. Mutable. USE THIS! Don't copy a million vectors per frame!!!
    ---@field y number The y component. Also mutable, please make use of the mutable state.
    ---@field add fun(self: vec2, other: vec2): number The + operator, but mutates self.
    ---@field sub fun(self: vec2, other: vec2): number The - operator, but mutates self.
    ---@field mul fun(self: vec2, other: vec2): number The * operator, but mutates self.
    ---@field div fun(self: vec2, other: vec2): number The / operator, but mutates self.
    ---@field mod fun(self: vec2, other: vec2): number The % operator, but mutates self.
    ---@field pow fun(self: vec2, other: vec2): number The ^ operator, but mutates self.
    ---@field add_num fun(self: vec2, x: number, y: number?): number -<p>The + operator, but mutates self.<br>You put in the raw x and y components instead of a vector!</p>y defaults to x
    ---@field sub_num fun(self: vec2, x: number, y: number?): number -<p>The - operator, but mutates self.<br>You put in the raw x and y components instead of a vector!</p>y defaults to x
    ---@field mul_num fun(self: vec2, x: number, y: number?): number -<p>The * operator, but mutates self.<br>You put in the raw x and y components instead of a vector!</p>y defaults to x
    ---@field div_num fun(self: vec2, x: number, y: number?): number -<p>The / operator, but mutates self.<br>You put in the raw x and y components instead of a vector!</p>y defaults to x
    ---@field mod_num fun(self: vec2, x: number, y: number?): number -<p>The % operator, but mutates self.<br>You put in the raw x and y components instead of a vector!</p>y defaults to x
    ---@field pow_num fun(self: vec2, x: number, y: number?): number -<p>The ^ operator, but mutates self.<br>You put in the raw x and y components instead of a vector!</p>y defaults to x
    ---@field unpack fun(self: vec2): number, number Returns self.x, self.y.
    ---@field set fun(self: vec2, other: vec2) Sets self.x and self.y to other.x and other.y.
    ---@field dot fun(self: vec2, other: vec2): number Dot product, pretty useful.
    ---@field cross fun(self: vec2, other: vec2): number Cross product, also pretty useful.
    ---@operator add(vec2): vec2
    ---@operator sub(vec2): vec2
    ---@operator mul(vec2): vec2
    ---@operator div(vec2): vec2
    ---@operator add(number): vec2
    ---@operator sub(number): vec2
    ---@operator mul(number): vec2
    ---@operator div(number): vec2
    local self = new(x or 0, y or 0)
    return self
end
---Copy an existing vec2
---@param copy vec2 The vector to copy.
---@return vec2
function vec2.copy(copy)
    return new(copy.x, copy.y)
end

local vec2mt = {}
vec2mt.__index = vec2mt
function vec2mt.add(a, b)
    a.x = a.x+b.x
    a.y = a.y+b.y
end
function vec2mt.sub(a, b)
    a.x = a.x-b.x
    a.y = a.y-b.y
end
function vec2mt.mul(a, b)
    a.x = a.x*b.x
    a.y = a.y*b.y
end
function vec2mt.div(a, b)
    a.x = a.x/b.x
    a.y = a.y/b.y
end
function vec2mt.mod(a, b)
    a.x = a.x%b.x
    a.y = a.y%b.y
end
function vec2mt.pow(a, b)
    a.x = a.x^b.x
    a.y = a.y^b.y
end
function vec2mt.add_num(a, x, y)
    a.x = a.x+x
    a.y = a.y+(y or x)
end
function vec2mt.sub_num(a, x, y)
    a.x = a.x-x
    a.y = a.y-(y or x)
end
function vec2mt.mul_num(a, x, y)
    a.x = a.x*x
    a.y = a.y*(y or x)
end
function vec2mt.div_num(a, x, y)
    a.x = a.x/x
    a.y = a.y/(y or x)
end
function vec2mt.mod_num(a, x, y)
    a.x = a.x%x
    a.y = a.y%(y or x)
end
function vec2mt.pow_num(a, x, y)
    a.x = a.x^x
    a.y = a.y^(y or x)
end
function vec2mt.unpack(self)
    return self.x, self.y
end
function vec2mt.set(self, other)
    self.x, self.y = other.x, other.y
end
function vec2mt.dot(a, b)
    return a.x*b.x + a.y*b.y
end
function vec2mt.cross(a, b)
    return a.x*b.y - a.y*b.x
end
function vec2mt.__add(a, b)
    if type(a) == "number" then new(a+b.x, a+b.y) end
    if type(b) == "number" then new(a.x+b, a.y+b) end
    return new(a.x+b.x, a.y+b.y)
end
function vec2mt.__sub(a, b)
    if type(a) == "number" then new(a-b.x, a-b.y) end
    if type(b) == "number" then new(a.x-b, a.y-b) end
    return new(a.x-b.x, a.y-b.y)
end
function vec2mt.__mul(a, b)
    if type(a) == "number" then new(a*b.x, a*b.y) end
    if type(b) == "number" then new(a.x*b, a.y*b) end
    return new(a.x*b.x, a.y*b.y)
end
function vec2mt.__div(a, b)
    if type(a) == "number" then new(a/b.x, a/b.y) end
    if type(b) == "number" then new(a.x/b, a.y/b) end
    return new(a.x/b.x, a.y/b.y)
end
function vec2mt.__mod(a, b)
    if type(a) == "number" then new(a%b.x, a%b.y) end
    if type(b) == "number" then new(a.x%b, a.y%b) end
    return new(a.x%b.x, a.y%b.y)
end
function vec2mt.__pow(a, b)
    if type(a) == "number" then new(a^b.x, a^b.y) end
    if type(b) == "number" then new(a.x^b, a.y^b) end
    return new(a.x^b.x, a.y^b.y)
end
function vec2mt.__tostring(a)
    return "vec2{x="..a.x..",y="..a.y.."}"
end

new = ffi.metatype("vec2", vec2mt)
return vec2