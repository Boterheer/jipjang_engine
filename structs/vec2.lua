local ffi = require("ffi")
ffi.cdef[[
    typedef struct {
        double x;
        double y;
    } vec2
]]

local new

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
    ---@field add fun(self: vec2, other: vec2): vec2 The + operator, but mutates self. Returns self.
    ---@field sub fun(self: vec2, other: vec2): vec2 The - operator, but mutates self. Returns self.
    ---@field mul fun(self: vec2, other: vec2): vec2 The * operator, but mutates self. Returns self.
    ---@field div fun(self: vec2, other: vec2): vec2 The / operator, but mutates self. Returns self.
    ---@field mod fun(self: vec2, other: vec2): vec2 The % operator, but mutates self. Returns self.
    ---@field pow fun(self: vec2, other: vec2): vec2 The ^ operator, but mutates self. Returns self.
    ---@field add_num fun(self: vec2, x: number, y: number?): vec2 -<p>The + operator, but mutates self. Returns self.<br>You put in the raw x and y components instead of a vector!</p>y defaults to x
    ---@field sub_num fun(self: vec2, x: number, y: number?): vec2 -<p>The - operator, but mutates self. Returns self.<br>You put in the raw x and y components instead of a vector!</p>y defaults to x
    ---@field mul_num fun(self: vec2, x: number, y: number?): vec2 -<p>The * operator, but mutates self. Returns self.<br>You put in the raw x and y components instead of a vector!</p>y defaults to x
    ---@field div_num fun(self: vec2, x: number, y: number?): vec2 -<p>The / operator, but mutates self. Returns self.<br>You put in the raw x and y components instead of a vector!</p>y defaults to x
    ---@field mod_num fun(self: vec2, x: number, y: number?): vec2 -<p>The % operator, but mutates self. Returns self.<br>You put in the raw x and y components instead of a vector!</p>y defaults to x
    ---@field pow_num fun(self: vec2, x: number, y: number?): vec2 -<p>The ^ operator, but mutates self. Returns self.<br>You put in the raw x and y components instead of a vector!</p>y defaults to x
    ---@field copy fun(self: vec2): vec2 Returns a copy of self.
    ---@field unpack fun(self: vec2): number, number Returns self.x, self.y.
    ---@field set fun(self: vec2, other: vec2) Sets self.x and self.y to other.x and other.y.
    ---@field dot fun(self: vec2, other: vec2): number Dot product, pretty useful.
    ---@field cross fun(self: vec2, other: vec2): number Cross product, also pretty useful.
    ---@field get_length2 fun(self: vec2): number Returns the squared length.
    ---@field get_length fun(self: vec2): number Returns the length.
    ---@field normalize fun(self: vec2): vec2 Normalizes self and returns self.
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
---Returns a vector2-formatted string with respective x and y values.
---@param x number
---@param y number
---@return string
function vec2.string(x, y)
    return "vec2{x="..x..",y="..y.."}"
end
---Returns vec2(0, 0)
---@return vec2
function vec2.zero()
    return new(0, 0)
end
---Returns vec2(1, 1)
---@return vec2
function vec2.one()
    return new(1, 1)
end
---Returns vec2(1, 0)
---@return vec2
function vec2.right()
    return new(1, 0)
end
---Returns vec2(0, -1)
---@return vec2
function vec2.up()
    return new(0, -1)
end

local vec2mt = {}
vec2mt.__index = vec2mt
function vec2mt.add(a, b)
    a.x = a.x+b.x
    a.y = a.y+b.y
    return a
end
function vec2mt.sub(a, b)
    a.x = a.x-b.x
    a.y = a.y-b.y
    return a
end
function vec2mt.mul(a, b)
    a.x = a.x*b.x
    a.y = a.y*b.y
    return a
end
function vec2mt.div(a, b)
    a.x = a.x/b.x
    a.y = a.y/b.y
    return a
end
function vec2mt.mod(a, b)
    a.x = a.x%b.x
    a.y = a.y%b.y
    return a
end
function vec2mt.pow(a, b)
    a.x = a.x^b.x
    a.y = a.y^b.y
    return a
end
function vec2mt.add_num(a, x, y)
    a.x = a.x+x
    a.y = a.y+(y or x)
    return a
end
function vec2mt.sub_num(a, x, y)
    a.x = a.x-x
    a.y = a.y-(y or x)
    return a
end
function vec2mt.mul_num(a, x, y)
    a.x = a.x*x
    a.y = a.y*(y or x)
    return a
end
function vec2mt.div_num(a, x, y)
    a.x = a.x/x
    a.y = a.y/(y or x)
    return a
end
function vec2mt.mod_num(a, x, y)
    a.x = a.x%x
    a.y = a.y%(y or x)
    return a
end
function vec2mt.pow_num(a, x, y)
    a.x = a.x^x
    a.y = a.y^(y or x)
    return a
end
function vec2mt.copy(self)
    return new(self.x, self.y)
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
function vec2mt.get_length2(self)
    return self.x*self.x+self.y*self.y
end
function vec2mt.get_length(self)
    return math.sqrt(self.x*self.x+self.y*self.y)
end
function vec2mt.normalize(self)
    local l = self:get_length()
    if l == 0 then return end
    self.x = self.x/l
    self.y = self.y/l
    return self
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
    return vec2.string(a.x, a.y)
end

new = ffi.metatype("vec2", vec2mt)
return vec2