---@class hooklib The best hooking system on the planet.
local hook = {}

local hookmt = {}
hookmt.__index = hookmt

---Create a new hook
---@return hook
function hook.new()
    ---@class hook<Arg, Ret> A hook. Pretty fast.
    ---@field connect fun(self, id: string, callback: fun(arg: Arg): Ret) Add a callback. Appends Current_mod to id
    ---@field disconnect fun(self, id: string) Remove a callback!
    ---@field replace fun(self, id: string, callback: fun(arg: Arg): Ret) Replace an existing callback (Appended when no matching id found)
    ---@field fire_collect fun(self, arg: Arg): Ret[] Fire the hook and collect the returned values.
    ---@field fire fun(self, arg: Arg) Fire the hook and ignore the returned values.
    ---@field [number] {id: string, callback: fun(arg: Arg): Ret} All callbacks. Fast!
    local self = setmetatable({
        callbacks = {}
    }, hookmt)
    return self
end
function hookmt.connect(self, id, callback)
    self.callbacks[#self.callbacks+1] = {id=Current_mod.."::"..id,callback=callback}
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