Player = {}
local players = {}

local lg = love.graphics
local input_maps = {
    {
        left = "left", right = "right", up = "up", down = "down",
        jump = "z", run = "x"
    }
}

local characters = require("src.player.characters")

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
    local char = characters[char_i]
    ---@class player: physics_obj
    ---@field character number
    ---@field input_map number
    ---@field powerup_state player_powerup_state
    ---@field animation string
    ---@field animation_frames table<string, number>
    ---@field x number
    ---@field y number
    ---@field width number
    ---@field height number
    ---@field vx number
    ---@field vy number
    ---@field facing number
    ---@field airtime number
    ---@field floor_slope number
    ---@field floor_friction number
    ---@field wall number
    ---@field falling boolean
    ---@field jump_timer number
    ---@field buffered_jump boolean
    local self = {
        character = char_i,
        input_map = input_i,
        powerup_state = "small",
        animation = "idle",
        animation_frames = {
            idle = 0,
            walk = 0,
            turn = 0,
            jump = 0,
            slide = 0
        },
        x_start = x,
        y_start = y,
        x = x,
        y = y,
        width = char.width,
        height = char.height,
        vx = 0,
        vy = 0,
        facing = 1,
        airtime = math.huge,
        floor_slope = 0,
        floor_friction = 1,
        wall = 0,
        falling = false,
        jump_timer = -1,
        buffered_jump = false,
        sliding = false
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
        if (not self.sliding) and (self.airtime < characters[self.character].powerup_stats[self.powerup_state].coyotetime) then return move/(1+math.abs(self.floor_slope)*0.5) end
    end,
    pre_move_y = function(self, move)
        self.airtime = self.airtime + 1
    end,
    collision_x = function(self, move, fix, rect)
        self.wall = -math.sign(self.vx)
        local stats, inp = characters[self.character].powerup_stats[self.powerup_state], input_maps[self.input_map]
        if stats.stop_on_wall then
            local bounce = stats.wall_bounce
            local bounce_static = stats.wall_bounce_static
            local bounceup_static = stats.wall_bounceup_static
            local bounceup = stats.wall_bounceup
            if stats.wall_bounce_nojump_modifier and (not lk.isDown(inp.jump)) then
                bounce = stats.wall_bounce_nojump
                bounce_static = stats.wall_bounce_nojump_static
                bounceup_static = stats.wall_bounceup_nojump_static
                bounceup = stats.wall_bounceup_nojump
            end

            self.vx = bounce_static and (math.sign(fix)*bounce_static) or bounce and (math.sign(fix)*math.abs(move)*bounce) or 0
            self.vy = bounceup_static and -bounceup_static or bounceup and self.vy - bounceup or self.vy
            if stats.wall_bounce_recharge_jump then
                self.jump_timer = stats.jump_time or -1
                self.airtime = math.huge
                self.falling = false
                self.buffered_jump = false
            end

            if self.vx ~= 0 then self.facing = math.sign(self.vx) end
        end
    end,
    collision_y = function(self, move, fix, rect, slope)
        if (fix > 0) and rect.t_type.hitable then
            local x, y = Tile.to_tile(rect.x, rect.y)
            Tile.set_tile(x, y, 2, 1)
            local ent = Entity.summon("block_anim", rect.x, rect.y, 0, 1, 1)
            ent.block_type = rect.t_type.index
            ent.block_x = x
            ent.block_y = y
            ent.vy = -0.5
        end

        if fix < 0 then
            self.floor_friction = rect.t_type.friction
            self.floor_slope = slope
            self.airtime = 0
            if self.sliding and (slope == 0) and (move > 0) then
                self.vy = -move*characters[self.character].powerup_stats[self.powerup_state].slope_slide_bounce
            end
            self.vy = self.vy + 0.1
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

    physics_callbacks.slope_physics = self.sliding
    physics_callbacks.nudge_up, physics_callbacks.nudge_down = stats.nudge_up, stats.nudge_down
    Physics_tick(self, physics_callbacks)
end
---@param self player
local function jump(self, stats, ax)
    self.vy = -stats.jump_force
    if stats.jump_boost then self.vx = self.vx + ax*stats.jump_boost end
    self.jump_timer = stats.jump_time or -1
    self.airtime = math.huge
    self.falling = false
    self.buffered_jump = false
    self.sliding = false
end
---@param self player
local function update_player(self)
    local inp = input_maps[self.input_map]

    local ax = btoint[lk.isDown(inp.right)]-btoint[lk.isDown(inp.left)]

    local char = characters[self.character]
    local stats = char.powerup_stats[self.powerup_state]

    if not lk.isDown(inp.jump) then self.buffered_jump = true end
    if lk.isDown(inp.down) and stats.can_slope_slide and (self.airtime < stats.coyotetime) and (self.floor_slope ~= 0) then
        self.sliding = true
    end

    if self.sliding then
        self.vy = self.vy + stats.slope_slide_gravity
        if self.airtime == 0 then
            self.vx = self.vx + stats.slope_slide_accel*self.floor_slope
            local dir = math.sign(self.vx)
            if self.floor_slope == 0 then self.vx = self.vx - dir*stats.slope_slide_friction end
            self.vx = math.clamp(self.vx, -stats.slope_slide_speed, stats.slope_slide_speed)
        end
        if (self.floor_slope == 0) and (math.abs(self.vx) < stats.slope_slide_stop) then self.sliding = false end

        if lk.isDown(inp.jump) and self.buffered_jump then
            jump(self, stats, ax)
        end
    else
        if ax ~= 0 then self.facing = ax end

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
            acceleration = stats.acceleration*self.floor_friction
            turn_acceleration = stats.turn_acceleration*self.floor_friction
            friction = stats.friction*self.floor_friction
            deceleration = stats.deceleration*self.floor_friction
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

        if stats.jump_type == "gravity" then
            if (self.vy > 0) or (not lk.isDown(inp.jump)) then self.falling = true end
        elseif stats.jump_type == "timer" then
            self.jump_timer = self.jump_timer - 1
            if not lk.isDown(inp.jump) then self.jump_timer = -1 end
            if self.jump_timer < 0 then self.falling = true end
        end

        if self.falling then self.vy = self.vy + ((self.vy < 0) and stats.jump_end_gravity or stats.gravity) elseif stats.jump_type == "gravity" then self.vy = self.vy + stats.jump_gravity end
        if self.vy > stats.max_fall_speed then self.vy = stats.max_fall_speed end

        if lk.isDown(inp.jump) and self.buffered_jump and (self.airtime < stats.coyotetime) then
            jump(self, stats, ax)
        end
    end

    physics_tick(self)
    if self.sliding then self.animation = "slide" else
        if self.airtime < stats.coyotetime then
            if self.vx == 0 then self.animation = "idle"
            elseif math.sign(self.vx) == -ax then self.animation = "turn"
            else self.animation = "walk"
            end
        else
            self.animation = "jump"
        end
    end

    local w = Tile.get_size()
    self.x = math.clamp(self.x, -8, w*16-8)

    local ents = Entity.get_entities()
    local bottom = self.y+self.height/2
    for i = 1, #ents do
        local ent = ents[i]
        if (ent.type_index ~= "block_anim") and Aabb(self, ent) then
            if self.sliding then
                Entity.trip(ent)
            else
                local top = ent.y-ent.height/2
                if ent.stompable and ((bottom-self.vy) < (top+6)) then
                    self.vy = -stats.stomp_force
                    self.falling = false
                    self.jump_timer = stats.jump_time or -1
                    self.buffered_jump = false
                    Entity.stomp(ent)
                else
                    Restart_level()
                end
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
    local anims = powerup.animations
    local anim_id = anims[self.animation] and self.animation or "idle"
    local anim_frames = self.animation_frames
    local anim = powerup.animations[anim_id]

    local frame = anim_frames[anim_id]
    frame = frame + anim.speed
    if anim.scale_speed then
        frame = frame + math.abs(self[anim.scale_speed])*anim.scale_factor
    end
    frame = frame%#anim
    anim_frames[anim_id] = frame

    lg.draw(powerup.image, anim[math.floor(frame)+1], math.floor(self.x), math.floor(self.y), 0, self.facing, 1, anim.origin_x, anim.origin_y)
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
