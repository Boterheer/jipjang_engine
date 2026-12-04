Vec2 = require("structs.vec2") ---The vector2 struct.
Transform = require("structs.transform") ---The transform struct.
Color = require("structs.color") ---The color struct.

Hook = require("classes.hook") ---The hook class!
Entity = require("classes.entity") ---The entity class!

Graphics = require("services.graphics") ---The graphics library.
Input = require("services.input") ---The input library :O
Run = require("services.events") ---The events!!

Script = require("classes.script")
Mod = require("classes.mod") ---The mod systems. Use Mod.create(name) at the top of your init file to actually make your mod!

local load_mods = {
    require("jipjang")
}

---@type {[string]: mod}
LoadedMods = {} ---All loaded mods!!

for i = 1, #load_mods do
    local mod = load_mods[i]
    ---@diagnostic disable-next-line: undefined-field, assign-type-mismatch
    LoadedMods[mod.name] = mod
end