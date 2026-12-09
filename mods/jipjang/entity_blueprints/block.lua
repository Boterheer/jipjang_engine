---@param mod mod.jipjang
return function(mod)
    Graphics.register_image(mod, "block", "images/block")
    Entity.register_blueprint(mod:register("block"), {
        image = mod:register("block"),
        hitbox_size = Vec2.new(16, 16),
        methods = {
            draw = function(self, arg)
                self:draw()
            end
        },
        on_summon = function(self)
            Run.draw.middleground[1]:entity_linkup(self, "draw")
        end
    })
end