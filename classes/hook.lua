---@class hooklib The best hooking system on the planet.
local hook = {}

local hookmt = {}
hookmt.__index = hookmt

---Create a new hook
---@return hook
function hook.new()
    ---@class hook<Arg, Ret> A hook. Pretty fast.
    ---@field callbacks {id: mod_register, callback: fun(arg: Arg): Ret}[] All callbacks. Fast!
    ---@field entity_callbacks {ent: entity, callback: fun(ent: entity, arg: Arg)} All entities linked to this hook.
    ---@field entity_linkup fun(self: hook, ent: entity, callback_id: string) Link an entity event to this hook.
    ---@field remove_entity_linkup fun(self: hook, ent: entity) Remove the entity links from this hook.
    ---@field register fun(self: hook, id: mod_register, callback: (fun(arg: Arg): Ret), after: string?, swap: boolean?) -<p>Add a callback.</p> `After ~= nil`: Insert this callback right after the callback with a matching `id`.<br>`swap == true`: Insert *before* instead.
    ---@field disconnect fun(self: hook, id: mod_register) Remove a callback!
    ---@field replace fun(self: hook, id: mod_register, callback: fun(arg: Arg): Ret) Replace an existing callback (Appended when no matching id found)
    ---@field fire_collect fun(self: hook, arg: Arg): Ret[] Fire the hook and collect the returned values.
    ---@field fire fun(self: hook, arg: Arg) Fire the hook and ignore the returned values.
    ---@field fire_entity fun(self: hook, arg: Arg) Fire the entity linkups.
    local self = setmetatable({}, hookmt)
    self.callbacks = {}
    self.entity_callbacks = {}
    return self
end
function hookmt.entity_linkup(self, ent, callback_id)
    ent.linked_hooks[self] = true
    self.entity_callbacks[#self.entity_callbacks+1] = {
        ent = ent,
        callback = ent.blueprint.data.methods[callback_id]
    }
end
function hookmt.remove_entity_linkup(self, ent)
    ent.linked_hooks[self] = nil
    local cb = self.entity_callbacks
    for i = #cb, 1, -1 do
        local callback = cb[i]
        if callback.ent == ent then table.remove(cb, i) end
    end
end
function hookmt.register(self, id, callback, after, swap)
    local insert = {id=id,callback=callback}
    local c = self.callbacks
    if after then
        for i = 1, #c do
            if c[i].id == after then
                if swap then
                    table.insert(c, i, insert)
                else
                    table.insert(c, i+1, insert)
                end
                return
            end
        end
    end
    if swap then
        table.insert(c, 1, insert)
        return
    end
    c[#c+1] = insert
end
function hookmt.disconnect(self, id)
    local c = self.callbacks
    for i = 1, #c do
        if c[i].id == id then
            table.remove(c, i)
            return
        end
    end
end
function hookmt.replace(self, id, callback)
    local c = self.callbacks
    local match = #c+1
    for i = 1, #c do
        if c[i].id == id then
            match = i
            break
        end
    end
    self.callbacks[match] = {id=id,callback=callback}
end
function hookmt.fire_collect(self, arg)
    local c = self.callbacks
    local result = {}
    for i = #c, 1, -1 do
        result[#result+1] = c[i].callback(arg)
    end
    return result
end
function hookmt.fire(self, arg)
    local c = self.callbacks
    for i = #c, 1, -1 do c[i].callback(arg) end
end
function hookmt.fire_entity(self, arg)
    local c = self.entity_callbacks
    for i = #c, 1, -1 do
        c[i].callback(c[i].ent, arg)
    end
end

return hook