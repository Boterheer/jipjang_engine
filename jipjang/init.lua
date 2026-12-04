local mod = Mod.create("jipjang")

Script.run(mod, "entity_blueprints.player")
local blueprint = Entity.get_blueprint(mod:register("player"))

---@type entity
local entity
Run.load:register(mod:register("spawn_player"), function()
    entity = blueprint:spawn(Transform.identity())
end)
Run.tick:register(mod:register("update_player"), function()
    local input = Input.get_vector("left", "right", "up", "down", true)
    entity.transform.position:add(input:mul_num(2))
    entity.transform.rotation = entity.transform.rotation + 0.01
end)
Run.draw.middleground[1]:register(mod:register("draw_player"), function()
    entity:draw()
end)

return mod