---@param mod mod.jipjang
return function(mod)
    Graphics.register_image(mod, "player", "images/player")
    Entity.register_blueprint(mod:register("player"), {
        image = mod:register("player"),
        hitbox_size = Vec2.new(16, 16)
    })
end