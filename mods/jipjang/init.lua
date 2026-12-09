---@class mod.jipjang: mod The jipjang engine's default base mod.

---@class mod.jipjang.dependencies The jipjang engine's dependencies.
---@field apple_library mod.apple_library The apple_library is simply a test dependency.

---@param mod mod.jipjang
---@param dependencies mod.jipjang.dependencies
return function(mod, dependencies)
    dependencies.apple_library.do_something() -- Easily call functions from other dependencies.

    -- Running external scripts is easy.
    Script.run(mod, dependencies, "entity_behaviors.directional_move") -- require() type syntax
    Script.run(mod, dependencies, "entity_blueprints.player")
    Script.run(mod, dependencies, "entity_blueprints.block")

    -- Blueprints are used to summon entities, get them using mod registers.
    local blueprint = Entity.get_blueprint(mod:register("player")) -- Blueprint for the player
    local blockprint = Entity.get_blueprint(mod:register("block")) -- Blueprint for the block

    -- Hook called on game load.
    Run.load:register(mod:register("spawn_player"), function()
        blueprint:spawn(Transform.identity()) -- Spawn the player at (0, 0)
        blockprint:spawn(Transform.new(Vec2.new(128, 0), 0, Vec2.one())) -- Spawn a collumn of 3 blocks.
        blockprint:spawn(Transform.new(Vec2.new(128, 16), 0, Vec2.one()))
        blockprint:spawn(Transform.new(Vec2.new(128, 32), 0, Vec2.one()))
    end)
end