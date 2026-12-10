---@param mod mod.jipjang
---@param dependencies mod.jipjang.dependencies
return function(mod, dependencies)
    Graphics.register_image(mod, "block", "images/block") -- Register the image in the engine for later use.
    Entity.register_blueprint(mod:register("block"), { -- Blueprints spawn entities.
        image = mod:register("block"), -- Reference the image from earlier
        hitbox_size = Vec2.new(16, 16), -- 16x16 hitbox is nice.
        methods = { -- Methods for later reference
            draw = function(self, _) -- Simply draw the entity. (_ means unused parameter)
                self:draw()
            end
        },
        behaviors = { -- Block doesn't have any behaviors.

        },
        on_summon = function(self) -- Called when an entity is summoned. Commonly used to link up methods to hooks.
            -- This can be confusing. It makes use of the layer system.
            -- draw.middleground[1] is a hook called on one of the graphics layers.
            -- entity_linkup basically links entity methods to hooks.
            Run.draw.middleground[1]:entity_linkup(self, "draw")
        end
    })
end