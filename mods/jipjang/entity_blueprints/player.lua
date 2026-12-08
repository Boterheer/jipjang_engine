---@param mod mod
return function(mod)
    Graphics.register_image(mod, "player", "images/player")
    Entity.register_blueprint(mod:register("player"), {
        image = mod:register("player")
    })
end