local ffi = require("ffi")
ffi.cdef[[
    typedef struct {
        double left;
        double right;
        double top;
        double bottom;
    } AABB
]]

local new

---@class AABBlib Create AABBs anywhere and everywhere you like.
local AABB = {}

---Create a new AABB.
---@param left number The left edge of the AABB.
---@param right number The right edge of the AABB.
---@param top number The top edge of the AABB.
---@param bottom number The bottom edge of the AABB.
---@return AABB
function AABB.new(left, right, top, bottom)
    ---@class AABB Represent an axis-aligned bounding box in 2D space. Fun.
    ---@field left number The left edge of the rect.
    ---@field right number The right edge of the rect.
    ---@field top number The top edge of the rect.
    ---@field bottom number The bottom edge of the rect.
    ---@field grow fun(self: AABB, by: vec2) Grow this AABB by `by` units.
    ---@field move fun(self: AABB, by: vec2) Move this AABB by `by` units.
    ---@field set_position fun(self: AABB, new_position: vec2) Move the center of this AABB to `new_position`.
    ---@field set_size fun(self: AABB, new_size: vec2) Change the size of this AABB to `new_size`.
    ---@field get_position fun(self: AABB): vec2 Returns the position of the center of this AABB.
    ---@field get_size fun(self: AABB): vec2 Returns the size of this AABB.
    ---@field get_x fun(self: AABB): number Returns the X coördinate of the center of this AABB.
    ---@field get_y fun(self: AABB): number Returns the Y coördinate of the center of this AABB.
    ---@field get_width fun(self: AABB): number Returns the Width of this AABB.
    ---@field get_height fun(self: AABB): number Returns the Height of this AABB.
    ---@field intersects_rect fun(self: AABB, other: AABB): boolean Returns true if this AABB intersects `other`.
    ---@field intersects_point fun(self: AABB, other: vec2): boolean Returns true if this AABB contains the point `other`.
    local self = new(left, right, top, bottom)
    return self
end
---Create a new AABB from XYWH.
---@param position vec2 The position of the AABB.
---@param size vec2 The size of the AABB.
---@return AABB
function AABB.xywh(position, size)
    local h_width, h_height = size.x/2, size.y/2
    return new(position.x-h_width, position.x+h_width, position.y-h_height, position.y+h_height)
end

local AABBmt = {}
AABBmt.__index = AABBmt
function AABBmt.grow(self, by)
    local h_byx, h_byy = by.x/2, by.y/2
    self.left = self.left-h_byx
    self.right = self.right+h_byx
    self.top = self.top-h_byy
    self.bottom = self.bottom+h_byy
end
function AABBmt.move(self, by)
    self.left = self.left+by.x
    self.right = self.right+by.x
    self.top = self.top+by.y
    self.bottom = self.bottom+by.y
end
function AABBmt.set_position(self, new_position)
    local mx, my = new_position.x-self:get_x(), new_position.y-self:get_y()
    self.left = self.left+mx
    self.right = self.right+mx
    self.top = self.top+my
    self.bottom = self.bottom+my
end
function AABBmt.set_size(self, new_size)
    local mx, my = (new_size.x-self:get_width())/2, (new_size.y-self:get_height())/2
    self.left = self.left-mx
    self.right = self.right+mx
    self.top = self.top-my
    self.bottom = self.bottom+my
end
function AABBmt.get_position(self)
    return Vec2.new(self:get_x(), self:get_y())
end
function AABBmt.get_size(self)
    return Vec2.new(self:get_width(), self:get_height())
end
function AABBmt.get_x(self)
    return (self.left+self.right)/2
end
function AABBmt.get_y(self)
    return (self.top+self.bottom)/2
end
function AABBmt.get_width(self)
    return self.right-self.left
end
function AABBmt.get_height(self)
    return self.bottom-self.top
end
function AABBmt.intersects_rect(self, other)
    return (self.right>other.left) and (self.left<other.right) and (self.bottom>other.top) and (self.top<other.bottom)
end
function AABBmt.intersects_point(self, other)
    return (self.right>other.x) and (self.left<other.x) and (self.bottom>other.y) and (self.top<other.y)
end
function AABBmt.__tostring(self)
    return "AABB{\n\tleft="..self.left.."\n\tright="..self.right.."\n\ttop="..self.top.."\n\tbottom="..self.bottom.."\n}"
end

new = ffi.metatype("AABB", AABBmt)
return AABB