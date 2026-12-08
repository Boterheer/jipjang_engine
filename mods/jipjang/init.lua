---@class mod.jipjang: mod The jipjang engine's default base mod.

---@class mod.jipjang.dependencies The jipjang engine's dependencies.
---@field apples_library_mod mod.apples_library_mod

---@param mod mod.jipjang
---@param dependencies mod.jipjang.dependencies
return function(mod, dependencies)
    dependencies.apples_library_mod.my_function()

    Script.run(mod, "entity_blueprints.player")
    local blueprint = Entity.get_blueprint(mod:register("player"))

    ---@type entity
    local entity
    Run.load:register(mod:register("spawn_player"), function()
        entity = blueprint:spawn(Transform.identity())
        print(entity.transform)
    end)
    Run.tick:register(mod:register("update_player"), function()
        local input = Input.get_vector("left", "right", "up", "down", true)
        entity.transform.position:add(input:mul_num(2))
        entity.transform.rotation = entity.transform.rotation + 0.01
    end)
    Run.draw.middleground[1]:register(mod:register("draw_player"), function()
        entity:draw()
    end)
end