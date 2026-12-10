---@class entitylib Awesome entity systems!!!
local entity = {}

local entitymt = {}
entitymt.__index = entitymt

local blueprintmt = {}
blueprintmt.__index = blueprintmt

local registered = {}
local registered_behaviors = {}

---@class behavior<T> Data sent to a behavior register
---@field constructor fun(self: T, entity: entity, params: table) Called when the behavior is linked to an entity.

---Register a new behavior
---@param id mod_register
---@param data behavior
function entity.register_behavior(id, data)
    registered_behaviors[id] = {__id=id, __index=data}
end

---@class entity_blueprint_data Data passed to the creation of an entity blueprint.
---@field image mod_register The image entities created by this blueprint use.
---@field hitbox_size vec2 The size of the entity's hitbox.
---@field on_summon fun(self: entity)? Called when an entity is summoned.
---@field methods {[string]: fun(self: entity, arg: any)}? Any methods for entities to use.
---@field behaviors {id: mod_register, conf: table}[] Any behaviors to link to summoned entities.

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

local hitbox_parents = {}
local hitboxes = {}
local entities = {}
local entity_behaviors = {}

---Returns the parent entity of the hitbox, but <u>OOONNNLLLYYY</u> if it has one.
---@param box hitbox The hitbox to check against.
---@return entity?
function entity.hitbox_has_parent(box)
    return hitbox_parents[box]
end

---@param bl entity_blueprint
function blueprintmt.spawn(bl, tr)
    local data = bl.data

    ---@class entity An entity in game.
    ---@field blueprint entity_blueprint The blueprint that spawned this entity.
    ---@field image mod_register The drawn image of this entity.
    ---@field transform transform This entity's in-world position.
    ---@field hitbox_size vec2 This entity's hitbox size.
    ---@field linked_hooks {[hook]: true?} Hooks linked to this entity. Used internally to clear hooks on entity destruction.
    ---@field destroy fun(self: entity) Destroy the entity. This can't be undone!!
    ---@field get_behavior fun(self: entity, id: mod_register): unknown Returns the matching behavior. Make sure to ---@type it for autocomplete!
    ---@field draw fun(self: entity) Draw this entity!
    ---@field update_box_ps fun(self: entity) Updates the hitbox position and size.
    ---@field update_box_hash fun(self: entity) Updates the hitbox spatial hash.
    ---@field update_box fun(self: entity) Updates the hitbox position, size and spatial hash.
    ---@field get_collisions fun(self: entity): hitbox[] Returns a list of hitboxes that collide with this entity.
    ---@field update_get_collisions fun(self: entity): hitbox[] Updates the hitbox before returning a list of hitboxes that collide with this entity.
    local self = setmetatable({}, entitymt)
    self.blueprint = bl
    self.image = data.image
    self.transform = tr
    self.hitbox_size = data.hitbox_size:copy()
    self.linked_hooks = {}
    local box = Hitbox.new(tr.position, data.hitbox_size)
    hitboxes[self] = box
    hitbox_parents[box] = self
    entities[#entities+1] = self
    local add_behavior = data.behaviors
    local b_added = {}
    local b_list = {}
    for i = 1, #add_behavior do
        local behavior = add_behavior[i]
        if b_added[behavior.id] then error("Duplicate behavior! "..behavior.id) end
        b_added[behavior.id] = true
        local b_class = registered_behaviors[behavior.id]
        local new = setmetatable({}, b_class)
        b_list[#b_list+1] = new
        new:constructor(self, behavior.conf)
    end
    entity_behaviors[self] = b_list
    if data.on_summon then data.on_summon(self) end
    return self
end

function entitymt.destroy(self)
    local box = hitboxes[self]
    hitboxes[self] = nil
    hitbox_parents[box] = nil
    box:destroy()
    entity_behaviors[self] = nil
    for i = 1, #entities do
        if entities[i] == self then table.remove(entities, i) break end
    end
    local hooks = self.linked_hooks
    for hook in pairs(hooks) do
        hook:remove_entity_linkup(self)
    end
end
function entitymt.get_behavior(self, id)
    local list = entity_behaviors[self]
    for i = 1, #list do
        local b = list[i]
        local cl = getmetatable(b)
        if cl.__id == id then return b end
    end
end
function entitymt.draw(self)
    Graphics.set_color(self.tint)
    Graphics.draw_image(self.image, self.transform)
    Graphics.set_color()
end

function entitymt.update_box_ps(self)
    local box = hitboxes[self]
    box.position:set(self.transform.position)
    box.size:set(self.hitbox_size)
end
function entitymt.update_box_hash(self)
    hitboxes[self]:update_hash()
end
function entitymt.update_box(self)
    local box = hitboxes[self]
    box.position:set(self.transform.position)
    box.size:set(self.hitbox_size)
    box:update_hash()
end
function entitymt.get_collisions(self)
    local box = hitboxes[self]
    return box:get_collisions()
end
function entitymt.update_get_collisions(self)
    local box = hitboxes[self]
    box.position:set(self.transform.position)
    box.size:set(self.hitbox_size)
    box:update_hash()
    return box:get_collisions()
end

return entity