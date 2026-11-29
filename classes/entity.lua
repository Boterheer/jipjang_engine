---@class entitylib Awesome entity systems!!! Use components or sum shi like that
local entity = {}

local entitymt = {}
entitymt.__index = entitymt

---Create a new entity.
---@param tr transform Not copied.
---@param image string The registered image to use.
---@param tint color Also not copied!!
---@param layer {layer: graphics_layer, id: integer} On what graphics layer to put this entity.
---@return entity
function entity.new(tr, image, tint, layer)
    ---@class entity An entity. Ultra-fast.
    ---@field transform transform This entity's transform.
    ---@field image string This entity's image.
    ---@field tint color The image tint!!
    ---@field layer {layer: graphics_layer, id: integer} This entity's graphics layer.
    ---@field draw fun(self: entity) Draw self to the screen.
    local self = setmetatable({}, entitymt)
    self.transform = tr
    self.image = image
    self.tint = tint
    self.layer = layer
    return self
end

function entitymt.draw(self)
    Graphics.set_layer(self.layer.layer, self.layer.id)
    Graphics.set_color(self.tint)
    Graphics.draw_image(self.image, self.transform)
    Graphics.set_color()
end

return entity