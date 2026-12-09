---@param mod mod.jipjang
return function(mod)
    Graphics.register_image(mod, "player", "images/player")
    Entity.register_blueprint(mod:register("player"), {
        image = mod:register("player"),
        hitbox_size = Vec2.new(16, 16),
        methods = {
            ---@param arg key_pressed_event_context
            key_pressed = function (self, arg)
                if arg.is_repeat then return end
                if arg.key == "space" then
                    self:destroy()
                end
            end,
            tick = function(self, arg)
                self.transform.rotation = self.transform.rotation + 0.05
                self.transform.position:add(Input.get_vector("left", "right", "up", "down", true):mul_num(2))

                local cols = self:update_get_collisions()
                for i = 1, #cols do
                    local ent = Entity.hitbox_has_parent(cols[i])
                    if not ent then goto continue end

                    ent:destroy()

                    ::continue::
                end
            end,
            draw = function(self, arg)
                self:draw()
            end
        },
        on_summon = function(self)
            Run.tick:entity_linkup(self, "tick")
            Run.draw.middleground[1]:entity_linkup(self, "draw")
            Input.key_pressed:entity_linkup(self, "key_pressed")
        end
    })
end