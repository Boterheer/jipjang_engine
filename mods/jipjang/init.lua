---@class mod.jipjang: mod The jipjang engine's default base mod.

---@class mod.jipjang.dependencies The jipjang engine's dependencies.

---@param mod mod.jipjang
---@param dependencies mod.jipjang.dependencies
return function(mod, dependencies)
    Script.run(mod, "entity_blueprints.player")
    Script.run(mod, "entity_blueprints.block")
    local blueprint = Entity.get_blueprint(mod:register("player"))
    local blockprint = Entity.get_blueprint(mod:register("block"))

    Run.load:register(mod:register("spawn_player"), function()
        blueprint:spawn(Transform.identity())
        blockprint:spawn(Transform.new(Vec2.new(128, 0), 0, Vec2.one()))
        blockprint:spawn(Transform.new(Vec2.new(128, 16), 0, Vec2.one()))
        blockprint:spawn(Transform.new(Vec2.new(128, 32), 0, Vec2.one()))
    end)
end