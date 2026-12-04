---@class modlib The mod system. You'll probably use mod:register(id) the most.
local mod = {}

local modmt = {}
modmt.__index = modmt

---@class mod_register A mod register.

---Done automatically.
---@param name string The mod name!!
---@return mod
function mod.create(name)
    ---@class mod The mod.
    ---@field name string The mod name.
    ---@field register fun(self: mod, id: string): mod_register Returns a mod register. It's actually a string but just use it as some value thingy abcdef
    local self = setmetatable({}, modmt)
    self.name = name
    return self
end

function modmt.register(self, id)
    return self.name.."::"..id
end

return mod