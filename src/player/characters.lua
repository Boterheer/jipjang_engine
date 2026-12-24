local lg = love.graphics
return {
    { -- JIPJANG ENGINE 1
        width = 14,
        height = 14,
        powerup_images = {
            small = {
                image = lg.newImage("assets/characters/jipjang_engine/player/small.png"),
                animations = {
                    idle = { speed = 0.0, origin_x = 8, origin_y = 8, lg.newQuad(0, 0, 16, 16, 18, 18) }
                }
            }
        },
        powerup_stats = {
            small = {
                coyotetime = 24,
                nudge_up = 4,
                nudge_down = 2,
                stop_on_ceil = false,

                move_type = "dynamic",
                acceleration = 0.04,
                turn_acceleration = 0.04,
                friction = 0.06,
                deceleration = 0.04,
                move_speed = 0.3,
                run_speed = 0.8,

                move_type_air_modifier = true,
                air_move_type = "dynamic",
                air_acceleration = 0.03,
                air_turn_acceleration = 0.03,
                air_friction = 0.03,
                air_deceleration = 0.004,
                air_move_speed = 0.6,
                air_run_speed = 1.2,

                jump_type = "gravity",
                jump_force = 1.2,
                jump_boost = 0.6,
                jump_end_gravity = 0.04,
                jump_gravity = 0.01,

                gravity = 0.03,
                max_fall_speed = 2.0,
                stomp_force = 1.8,

                stop_on_wall = true,
                wall_bounceup_static = 1,
                wall_bounce_recharge_jump = true,

                wall_bounce_nojump_modifier = true,
                wall_bounceup_nojump_static = -0.5
            }
        }
    },

    { -- SMA4 MARIO
        width = 10,
        height = 15,
        powerup_images = {
            small = {
                image = lg.newImage("assets/characters/sma4/mario/small.png"),
                animations = {
                    idle = { speed = 0.0, origin_x = 8, origin_y = 8, lg.newQuad(0, 0, 16, 16, 72, 90) },
                    walk = { speed = 0.005, scale_speed = "vx", scale_factor = 0.15, origin_x = 8, origin_y = 8, lg.newQuad(18, 0, 16, 16, 72, 90), lg.newQuad(0, 0, 16, 16, 72, 90) },
                    turn = { speed = 0.0, origin_x = 8, origin_y = 8, lg.newQuad(18*3, 0, 16, 16, 72, 90) },
                    jump = { speed = 0.0, origin_x = 8, origin_y = 8, lg.newQuad(18*2, 0, 16, 16, 72, 90) },
                    fall = { speed = 0.0, origin_x = 8, origin_y = 8, lg.newQuad(18*2, 0, 16, 16, 72, 90) },
                    slide = { speed = 0.0, origin_x = 8, origin_y = 8, lg.newQuad(0, 18*2, 16, 16, 72, 90) }
                }
            }
        },
        powerup_stats = {
            small = {
                coyotetime = 32,
                nudge_up = 4,
                nudge_down = 2,
                stop_on_ceil = true,

                move_type = "dynamic",
                acceleration = 0.006,
                turn_acceleration = 0.01,
                friction = 0.02,
                deceleration = 0.01,
                move_speed = 0.3,
                run_speed = 0.8,

                move_type_air_modifier = true,
                air_move_type = "dynamic",
                air_acceleration = 0.01,
                air_turn_acceleration = 0.015,
                air_friction = 0,
                air_deceleration = 0,
                air_move_speed = 0.3,
                air_run_speed = 0.8,

                jump_type = "timer",
                jump_force = 1,
                jump_boost = 0,
                jump_end_gravity = 0.03,
                jump_time = 60,

                gravity = 0.02,
                max_fall_speed = 2.0,
                stomp_force = 1.4,

                can_slope_slide = true,
                slope_slide_accel = 0.01,
                slope_slide_friction = 0.01,
                slope_slide_speed = 1.4,
                slope_slide_bounce = 0.4,
                slope_slide_gravity = 0.016,
                slope_slide_stop = 0.01,

                stop_on_wall = true,
                wall_bounceup_static = 1,
                wall_bounce_static = 0.8,
                wall_bounce_recharge_jump = true,

                wall_bounce_nojump_modifier = true,
                wall_bounceup_nojump = 0.015
            }
        }
    }
}