---@class behaviorlib Add behavior to entity blueprints
local behavior = {}

local registered = {}
local linked = {}

local behaviormt = {}
behaviormt.__index = behaviormt

---@class behavior_data<Inst, Params> Data sent to a behavior register
---@field constructor fun(self: Inst, entity: entity, params: Params) Called when the behavior is linked to an entity.

---Register a new behavior
---@param id mod_register
---@param data behavior_data
function behavior.register(id, data)
    ---@class behavior<T> A registered behavior.
    ---@field id mod_register The id of this behavior.
    ---@field link fun(self: behavior, entity: entity, params: T) Link self to entity and send data params.
    local self = setmetatable({__index=data}, behaviormt)
    self.id = id
    registered[id] = self
end
---Returns the registered behavior.
---@generic T
---@param id mod_register What behavior to get.
---@param _typename `T` The type of parameters.
---@return behavior<T>
function behavior.get(id, _typename)
    return registered[id]
end
---Returns the behavior instance linked to the entity.
---@generic T
---@param id mod_register The id of the behavior.
---@param ent entity The entity the behavior is linked to.
---@param _typename `T` The type of the behavior.
---@return T
function behavior.get_linked(id, ent, _typename)
    return linked[ent][id]
end
---Clears all behaviors linked to the entity.
---@param ent entity The entity to clear behaviors of.
function behavior.clear(ent)
    linked[ent] = nil
end
function behaviormt.link(self, entity, params)
    local new = setmetatable({}, self)
    new:constructor(entity, params)
    local l = linked[entity] or {}
    l[self.id] = new
    linked[entity] = l
end

return behavior