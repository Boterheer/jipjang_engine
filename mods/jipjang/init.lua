---@class mod.jipjang: mod The jipjang engine's default base mod.

---@class mod.jipjang.dependencies The jipjang engine's dependencies.

---@param mod mod.jipjang
---@param dependencies mod.jipjang.dependencies
return function(mod, dependencies)
    Script.run(mod, "entity_blueprints.player")
    Script.run(mod, "entity_blueprints.block")
    local blueprint = Entity.get_blueprint(mod:register("player"))
    local blockprint = Entity.get_blueprint(mod:register("block"))

    ---@type entity
    local entity
    ---@type entity
    local block
    Run.load:register(mod:register("spawn_player"), function()
        entity = blueprint:spawn(Transform.identity())
        block = blockprint:spawn(Transform.identity())
    end)
    Run.tick:register(mod:register("update_player"), function()
        local input = Input.get_vector("left", "right", "up", "down", true)
        entity.transform.position:add(input:mul_num(2))
        entity.transform.rotation = entity.transform.rotation + 0.01
        entity:update_box()
        print(#entity:update_get_collisions())
    end)
    Run.draw.middleground[1]:register(mod:register("draw_player"), function()
        block:draw()
        entity:draw()
    end)
end