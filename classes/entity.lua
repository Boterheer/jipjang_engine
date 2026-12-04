---@class entitylib Awesome entity systems!!! Use components or sum shi like that
local entity = {}

local entitymt = {}
entitymt.__index = entitymt

local blueprintmt = {}
blueprintmt.__index = blueprintmt

local registered = {}

---@class entity_blueprint_data Data passed to the creation of an entity blueprint.
---@field image mod_register The image entities created by this blueprint use.
---@field layer {layer: graphics_layer, id: integer}? The graphics layer spawned entities use. Default is middleground 1.

---Creates a new entity blueprint. Use blueprints to spawn entities!
---@param id mod_register
---@param data entity_blueprint_data
function entity.register_blueprint(id, data)
    ---@class entity_blueprint A blueprint used to contain entity spawn data.
    ---@field spawn fun(self: entity_blueprint, tr: transform): entity Transform not copied btw.
    local self = setmetatable({data=data}, blueprintmt)
    registered[id] = self
end

---Returns a registered blueprint
---@param id mod_register You need to know the register to get the blueprint.
---@return entity_blueprint
function entity.get_blueprint(id)
    return registered[id]
end
---@param bl entity_blueprint
function blueprintmt.spawn(bl, tr)
    local data = bl.data
    local layer = data.layer and {layer=data.layer.layer, id=data.layer.id} or {layer="middleground", id=1}

    ---@class entity An entity in game.
    ---@field image mod_register The drawn image of this entity.
    ---@field layer {layer: graphics_layer, id: integer} This entity's graphics layer.
    ---@field transform transform This entity's in-world position.
    ---@field draw fun(self: entity) Draw this entity!
    local self = setmetatable({}, entitymt)
    self.image = data.image
    self.layer = layer
    self.transform = tr
    return self
end

function entitymt.draw(self)
    Graphics.set_layer(self.layer.layer, self.layer.id)
    Graphics.set_color(self.tint)
    Graphics.draw_image(self.image, self.transform)
    Graphics.set_color()
end

return entity