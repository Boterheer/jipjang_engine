Player = {}
local players = {}

local lg = love.graphics
local input_maps = {
    {
        left = "left", right = "right", up = "up", down = "down",
        jump = "z", run = "x"
    }
}

local characters = {
    {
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
    }
}

---@alias player_powerup_state
---| "small"
---| "big"
---| "fire_flower"

---@param x number
---@param y number
---@param input_i number
---@param char_i number
---@return player
function Player.new(x, y, input_i, char_i)
    ---@class player: physics_obj
    ---@field character number
    ---@field input_map number
    ---@field powerup_state player_powerup_state
    ---@field x number
    ---@field y number
    ---@field width number
    ---@field height number
    ---@field vx number
    ---@field vy number
    ---@field airtime number
    ---@field wall number
    ---@field falling boolean
    ---@field jump_timer number
    ---@field buffered_jump boolean
    local self = {
        character = char_i,
        input_map = input_i,
        powerup_state = "small",
        x_start = x,
        y_start = y,
        x = x,
        y = y,
        width = 14,
        height = 14,
        vx = 0,
        vy = 0,
        airtime = math.huge,
        wall = 0,
        falling = false,
        jump_timer = -1,
        buffered_jump = false
    }

    players[#players+1] = self
    return self
end
---@param ply player
function Player.reset(ply)
    ply.x, ply.y = ply.x_start, ply.y_start
    ply.vx, ply.vy = 0, 0
    ply.powerup_state = "small"
    ply.airtime = math.huge
    ply.wall = 0
    ply.falling = false
    ply.jump_timer = -1
    ply.buffered_jump = false
end

local lk = love.keyboard
local btoint = {[true]=1,[false]=0}

local physics_callbacks = {
    slope_physics = false,

    pre_move_x = function(self, move)
        self.wall = 0
    end,
    pre_move_y = function(self, move)
        self.airtime = self.airtime + 1
    end,
    collision_x = function(self, move, fix, rect)
        self.wall = -math.sign(self.vx)
        local stats, inp = characters[self.character].powerup_stats[self.powerup_state], input_maps[self.input_map]
        if stats.stop_on_wall then
            local bounce = stats.wall_bounce
            local bounceup_static = stats.wall_bounceup_static
            local bounceup = stats.wall_bounceup
            if stats.wall_bounce_nojump_modifier and (not lk.isDown(inp.jump)) then
                bounce = stats.wall_bounce_nojump
                bounceup_static = stats.wall_bounceup_nojump_static
                bounceup = stats.wall_bounceup_nojump
            end

            self.vx = bounce and -self.vx * bounce or 0
            self.vy = bounceup_static and -bounceup_static or bounceup and self.vy - bounceup or self.vy
            if stats.wall_bounce_recharge_jump then
                self.jump_timer = stats.jump_time or -1
                self.airtime = math.huge
                self.falling = false
                self.buffered_jump = false
            end
        end
    end,
    collision_y = function(self, move, fix, rect)
        if fix < 0 then
            self.airtime = 0
        elseif characters[self.character].powerup_stats[self.powerup_state].stop_on_ceil then
            self.jump_timer = -1
        else
            self.vy = move
        end
    end
}

---@param self player
local function physics_tick(self)
    local char = characters[self.character]
    local stats = char.powerup_stats[self.powerup_state]

    physics_callbacks.nudge_up, physics_callbacks.nudge_down = stats.nudge_up, stats.nudge_down
    Physics_tick(self, physics_callbacks)
end
---@param self player
local function update_player(self)
    local inp = input_maps[self.input_map]

    local ax = btoint[lk.isDown(inp.right)]-btoint[lk.isDown(inp.left)]

    local char = characters[self.character]
    local stats = char.powerup_stats[self.powerup_state]

    do
        local move_type = stats.air_move_type
        local move_speed = stats.air_move_speed
        local run_speed = stats.air_run_speed
        local acceleration = stats.air_acceleration
        local turn_acceleration = stats.air_turn_acceleration
        local friction = stats.air_friction
        local deceleration = stats.air_deceleration
        if (not stats.move_type_air_modifier) or (self.airtime < stats.coyotetime) then
            move_type = stats.move_type
            move_speed = stats.move_speed
            run_speed = stats.run_speed
            acceleration = stats.acceleration
            turn_acceleration = stats.turn_acceleration
            friction = stats.friction
            deceleration = stats.deceleration
        end

        if move_type == "instantstop" then
            self.vx = 0
        elseif move_type == "gradualstop" then
            if self.vx > 0 then self.vx = math.max(self.vx-friction, 0) end
            if self.vx < 0 then self.vx = math.min(self.vx+friction, 0) end
        else
            local speed = lk.isDown(inp.run) and run_speed or move_speed
            if move_type == "static" then
                self.vx = ax*speed
            elseif move_type == "dynamic" then
                if ax == 0 then
                    if self.vx > 0 then self.vx = math.max(self.vx-friction, 0) end
                    if self.vx < 0 then self.vx = math.min(self.vx+friction, 0) end
                else
                    local sp = self.vx*ax
                    if sp > speed then
                        self.vx = self.vx - ax*deceleration
                        if self.vx*ax < speed then self.vx = ax*speed end
                    else
                        if math.sign(self.vx) ~= ax then self.vx = self.vx + turn_acceleration*ax
                        else self.vx = self.vx + acceleration*ax end

                        if self.vx*ax > speed then self.vx = ax*speed end
                    end
                end
            end
        end
    end

    if stats.jump_type == "gravity" then
        if (self.vy > 0) or (not lk.isDown(inp.jump)) then self.falling = true end
    elseif stats.jump_type == "timer" then
        self.jump_timer = self.jump_timer - 1
        if not lk.isDown(inp.jump) then self.jump_timer = -1 end
        if self.jump_timer < 0 then self.falling = true end
    end

    if self.falling then self.vy = self.vy + ((self.vy < 0) and stats.jump_end_gravity or stats.gravity) elseif stats.jump_type == "gravity" then self.vy = self.vy + stats.jump_gravity end
    if self.vy > stats.max_fall_speed then self.vy = stats.max_fall_speed end

    if not lk.isDown(inp.jump) then self.buffered_jump = true end
    if lk.isDown(inp.jump) and self.buffered_jump and (self.airtime < stats.coyotetime) then
        self.vy = -stats.jump_force
        if stats.jump_boost then self.vx = self.vx + ax*stats.jump_boost end
        self.jump_timer = stats.jump_time or -1
        self.airtime = math.huge
        self.falling = false
        self.buffered_jump = false
    end

    physics_tick(self)

    local w = Tile.get_size()
    self.x = math.clamp(self.x, -8, w*16-8)

    local ents = Entity.get_entities()
    local bottom = self.y+self.height/2
    for i = 1, #ents do
        local ent = ents[i]
        if Aabb(self, ent) then
            local top = ent.y-ent.height/2
            if ent.stompable and ((bottom-self.vy) < (top+6)) then
                self.vy = -stats.stomp_force
                self.falling = false
                self.jump_timer = stats.jump_time or -1
                self.buffered_jump = false
                ent.destroy = true
                ent.respawn = false
            else
                Restart_level()
            end
        end
    end

    local bound = Tile.get_lower_bound()
    if self.y > bound then
        Restart_level()
    end
end
---@param self player
local function draw_player(self)
    local char = characters[self.character]
    local powerup = char.powerup_images[self.powerup_state]
    local anim = powerup.animations.idle
    lg.draw(powerup.image, anim[1], self.x, self.y, 0, 1, 1, anim.origin_x, anim.origin_y)
end

function Player.update()
    for i = #players, 1, -1 do
        update_player(players[i])
    end
end
function Player.draw()
    for i = 1, #players do
        draw_player(players[i])
    end
end

---@return player[]
function Player.get_players()
    return players
end
