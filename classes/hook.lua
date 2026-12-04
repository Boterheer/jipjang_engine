---@class hooklib The best hooking system on the planet.
local hook = {}

local hookmt = {}
hookmt.__index = hookmt

---Create a new hook
---@return hook
function hook.new()
    ---@class hook<Arg, Ret> A hook. Pretty fast.
    ---@field register fun(self: hook, id: mod_register, callback: (fun(arg: Arg): Ret), after: string?, swap: boolean?) -<p>Add a callback.</p> `After ~= nil`: Insert this callback right after the callback with a matching `id`.<br>`swap == true`: Insert *before* instead.
    ---@field disconnect fun(self: hook, id: mod_register) Remove a callback!
    ---@field replace fun(self: hook, id: mod_register, callback: fun(arg: Arg): Ret) Replace an existing callback (Appended when no matching id found)
    ---@field fire_collect fun(self: hook, arg: Arg): Ret[] Fire the hook and collect the returned values.
    ---@field fire fun(self: hook, arg: Arg) Fire the hook and ignore the returned values.
    ---@field [number] {id: mod_register, callback: fun(arg: Arg): Ret} All callbacks. Fast!
    local self = setmetatable({}, hookmt)
    self.callbacks = {}
    return self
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
    for i = 1, #c do
        result[#result+1] = c[i].callback(arg)
    end
    return result
end
function hookmt.fire(self, arg)
    local c = self.callbacks
    for i = 1, #c do c[i].callback(arg) end
end

return hook