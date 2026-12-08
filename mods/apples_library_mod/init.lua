---@class mod.apples_library_mod: mod The test library mod
---@field my_function fun() The test function

---@class mod.apples_library_mod.dependencies The test library mod's dependencies

---@param mod mod.apples_library_mod
---@param dependencies mod.apples_library_mod.dependencies
return function(mod, dependencies)
    function mod.my_function()
        print("Hello, World!")
    end
end