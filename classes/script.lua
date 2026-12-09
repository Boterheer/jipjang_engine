---@class scriptlib Manage the scripts in your mod.
local script = {}

local registered = {}

---Load a script. Super laggy. The script can later be called. Basically `require`s the script and does a type check and puts it in an object.
---@param mod mod The mod to pass to the scripts.
---@param dependencies {[string]: mod} Also pass the mod's dependencies please.
---@param id string The id to register the script in.
---@param path string The path to the script. Uses lua's module notation (meaning "folder.subfolder.script" instead of "folder/subfolder/script.lua".)
function script.register(mod, dependencies, id, path)
    local req = require("mods."..mod.name.."."..path)
    assert(type(req) == "function", "Scripts should return a function.")
    local fn = function()
        req(mod, dependencies)
    end
    registered[mod:register(id)] = fn
end
---Run a script without registering. Still super laggy, but at least doesn't use RAM.
---@param mod mod The mod to pass to the scripts.
---@param dependencies {[string]: mod} Also pass the mod's dependencies please.
---@param path string The path to the script. Uses lua's module notation (meaning "folder.subfolder.script" instead of "folder/subfolder/script.lua".)
function script.run(mod, dependencies, path)
    local req = require("mods."..mod.name.."."..path)
    assert(type(req) == "function", "Scripts should return a function.")
    req(mod, dependencies)
end

---Returns a script with matching id. Not laggy at all.
---@param id mod_register
---@return fun()
function script.get(id)
    return registered[id]
end

return script