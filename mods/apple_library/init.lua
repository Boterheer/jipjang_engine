---@class mod.apple_library: mod
---@field do_something fun()

---@class mod.apple_library.dependencies

-- A test library mod, mods are loaded in alphabetical order.

---@param mod mod.apple_library
---@param dependencies mod.apple_library.dependencies
return function(mod, dependencies)
    function mod.do_something()
        print("Hello, apple library!") -- Simple do_something function
    end
end