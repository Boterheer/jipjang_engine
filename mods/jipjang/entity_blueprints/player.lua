---@param mod mod.jipjang
---@param dependencies mod.jipjang.dependencies
return function(mod, dependencies)
    Graphics.register_image(mod, "player", "images/player") -- Register the player image.
    Entity.register_blueprint(mod:register("player"), { -- Register a blueprint.
        image = mod:register("player"), -- Use the player image.
        hitbox_size = Vec2.new(16, 16), -- Define the size.
        methods = { -- 3 methods to use. I'll explain them one-by-one.
            ---@param arg key_pressed_event_context key_pressed_event_context is data sent with a keypressed event.
            key_pressed = function (self, arg)
                if arg.is_repeat then return end -- Return early when it's a repeated key like this: aaaaaaaaaa
                if arg.key == "space" then -- When the key is "space", self-destruct!
                    self:destroy()
                end
            end,
            tick = function(self, _) -- Tick doesn't come with any data.
                self.transform.rotation = self.transform.rotation + 0.05 -- Rotate counter-clockwise.

                ---@type mod.jipjang.behaviors.directional_move
                local movement = self:get_behavior(mod:register("directional_move")) -- Get the directional_move behavior added earlier.
                movement:move_tick() -- Call a move tick.

                local cols = self:update_get_collisions() -- update_get_collisions moves the hitbox before checking for collisions.
                for i = 1, #cols do -- Loop over all collisions
                    local ent = Entity.hitbox_has_parent(cols[i]) -- Check if the collided hitbox has a parent entity.
                    if not ent then goto continue end -- If not, skip over it.
                    ent:destroy() -- Else, destroy it
                    ::continue::
                end
            end,
            draw = function(self, _) -- Draw this entity here.
                self:draw()
            end
        },
        behaviors = {
            {
                id = mod:register("directional_move"), -- The player uses directional movement.
                conf = {
                    speed = 2 -- Pass in the requested movement speed as well.
                }
            }
        },
        on_summon = function(self) -- When this entity is summoned, link up the 3 events.
            Run.tick:entity_linkup(self, "tick")
            Run.draw.middleground[1]:entity_linkup(self, "draw")
            Input.key_pressed:entity_linkup(self, "key_pressed")
        end
    })
end