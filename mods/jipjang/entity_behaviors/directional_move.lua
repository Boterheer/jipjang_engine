---@param mod mod.jipjang
---@param dependencies mod.jipjang.dependencies
return function(mod, dependencies)
    ---@class mod.jipjang.behaviors.directional_move.data: behavior<mod.jipjang.behaviors.directional_move>
    ---@field move_tick fun(self: mod.jipjang.behaviors.directional_move)

    ---@class mod.jipjang.behaviors.directional_move: mod.jipjang.behaviors.directional_move.data
    ---@field entity entity
    ---@field speed number

    ---@type mod.jipjang.behaviors.directional_move.data
    local directional_move = {
        constructor = function(self, entity, params) -- Constructor is called when the behavior is linked to an entity.
            self.entity = entity -- Just add the fields, and you're good to go.
            self.speed = params.speed
        end,
        move_tick = function(self) -- Move_tick is simply a method that linked entities can use.
            local ent, speed = self.entity, self.speed
            -- Vector stuff ahead, I'll explain this as good as I can.
            ent.transform.position:add( -- Position:add basically moves the entity in space.
                Input.get_vector( -- Input.get_vector returns a vector pointing in the direction you press the keys.
                    "left", "right", "up", "down", -- The keys, left-right-up-down are nice controls to move a character. The vector will point in the direction you press the keys.
                    true -- This `true` makes the vector normalized, preventing you to move faster diagonally.
                )
                :mul_num(speed) -- Multiply the vector by speed to make the player move as fast as you want.
            )
        end
    }
    -- Then register the behavior to save it in RAM.
    Entity.register_behavior(mod:register("directional_move"), directional_move)
end