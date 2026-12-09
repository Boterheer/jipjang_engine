---@param mod mod.jipjang
---@param dependencies mod.jipjang.dependencies
return function(mod, dependencies)
    -- A lot of typedef here. I'll explain it step-by-step.

    -- The line below defines the type of a behavior instance.
    -- A behavior instance is a behavior linked to an entity.

    ---@class mod.jipjang.behaviors.directional_move.instance: mod.jipjang.behaviors.directional_move
    ---@field entity entity
    ---@field speed number

    -- Here I define the type of data sent to behavior:link.

    ---@class mod.jipjang.behaviors.directional_move.parameters
    ---@field speed number

    -- And lastly, I hook it all together and define the actual behavior class below, which contains the methods.

    ---@class mod.jipjang.behaviors.directional_move: behavior_data<mod.jipjang.behaviors.directional_move.instance, mod.jipjang.behaviors.directional_move.parameters>
    ---@field move_tick fun(self: mod.jipjang.behaviors.directional_move.instance)

    ---@type mod.jipjang.behaviors.directional_move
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
    Behavior.register(mod:register("directional_move"), directional_move)
end