local yml = require("libraries.tinyyaml")

Vec2 = require("structs.vec2") ---The vector2 struct.
Transform = require("structs.transform") ---The transform struct.
Color = require("structs.color") ---The color struct.
AABB = require("structs.AABB")

Hook = require("classes.hook") ---The hook class!
Hitbox = require("classes.hitbox") ---The hitbox class!
Entity = require("classes.entity") ---The entity class!
Behavior = require("classes.behavior") ---The behavior class!!

Graphics = require("services.graphics") ---The graphics library.
Input = require("services.input") ---The input library :O
Run = require("services.events") ---The events!!

Script = require("classes.script")
Mod = require("classes.mod") ---The mod systems. Use Mod.create(name) at the top of your init file to actually make your mod!

local lf = love.filesystem
local to_load = lf.getDirectoryItems("mods")

local load_mods = {}
for i = 1, #to_load do
    local mod = to_load[i]
    local obj = yml.parse(lf.read("mods/"..mod.."/init.dependencies.yml"))
    obj.name = mod
    load_mods[#load_mods+1] = obj
end
table.sort(load_mods, function(a, b)
    return a.name:lower() < b.name:lower()
end)

local loaded_mods = {}
while #load_mods > 0 do
    for i = #load_mods, 1, -1 do
        local mod = load_mods[i]
        for j = 1, #mod.dependencies do
            if not loaded_mods[mod.dependencies[j]] then goto continue end
        end
        local inst = Mod.create(mod.name)
        require("mods."..mod.name)(inst, loaded_mods)
        table.remove(load_mods, i)
        loaded_mods[mod.name] = inst
        ::continue::
    end
end