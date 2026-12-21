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

                move_type = "static",
                move_speed = 0.3,
                run_speed = 0.8,

                move_type_air_modifier = true,
                air_move_type = "dynamic",
                air_acceleration = 0.03,
                air_turn_acceleration = 0.03,
                air_friction = 0.03,
                air_deceleration = 0.004,
                air_move_speed = 0.3,
                air_run_speed = 0.8,

                jump_type = "gravity",
                jump_force = 1.2,
                jump_boost = 0.6,
                jump_gravity = 0.01,

                gravity = 0.02,
                max_fall_speed = 2,

                stop_on_wall = true,
                wall_bounceup_static = 1,
                wall_bounce_recharge_jump = true,

                wall_bounce_nojump_modifier = true,
                wall_bounceup_nojump_static = -1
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
    ---@class player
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

local lk = love.keyboard
local btoint = {[true]=1,[false]=0}
local col_fix_margin = 0.000001

local tile_to_shape = {
    block = function(t_type, x, y)
        return {
            {x = x, y = y, width = 16, height = 16, solid = t_type.solid}
        }
    end,
    slab = function(t_type, x, y)
        return {
            {x = x, y = y+4, width = 16, height = 8, solid = t_type.solid}
        }
    end,
    slab_top = function(t_type, x, y)
        return {
            {x = x, y = y-4, width = 16, height = 8, solid = t_type.solid}
        }
    end,
    vslab_l = function(t_type, x, y)
        return {
            {x = x-4, y = y, width = 8, height = 16, solid = t_type.solid}
        }
    end,
    vslab_r = function(t_type, x, y)
        return {
            {x = x+4, y = y, width = 8, height = 16, solid = t_type.solid}
        }
    end,

    stairs_l = function(t_type, x, y)
        return {
            {x = x+4, y = y+4, width = 8, height = 8, solid = t_type.solid},
            {x = x-4, y = y, width = 8, height = 16, solid = t_type.solid},
        }
    end,
    stairs_r = function(t_type, x, y)
        return {
            {x = x-4, y = y+4, width = 8, height = 8, solid = t_type.solid},
            {x = x+4, y = y, width = 8, height = 16, solid = t_type.solid},
        }
    end,
    ud_stairs_l = function(t_type, x, y)
        return {
            {x = x+4, y = y-4, width = 8, height = 8, solid = t_type.solid},
            {x = x-4, y = y, width = 8, height = 16, solid = t_type.solid},
        }
    end,
    ud_stairs_r = function(t_type, x, y)
        return {
            {x = x-4, y = y-4, width = 8, height = 8, solid = t_type.solid},
            {x = x+4, y = y, width = 8, height = 16, solid = t_type.solid},
        }
    end,

    slope_l = function(t_type, x, y)
        return {
            {x = x, y = y, width = 16, height = 16, solid = t_type.solid, slope="l"}
        }
    end,
    slope_r = function(t_type, x, y)
        return {
            {x = x, y = y, width = 16, height = 16, solid = t_type.solid, slope="r"}
        }
    end,
    ud_slope_l = function(t_type, x, y)
        return {
            {x = x, y = y, width = 16, height = 16, solid = t_type.solid, slope="ud_l"}
        }
    end,
    ud_slope_r = function(t_type, x, y)
        return {
            {x = x, y = y, width = 16, height = 16, solid = t_type.solid, slope="ud_r"}
        }
    end,

    gentleslope_bottom_l = function(t_type, x, y)
        return {
            {x = x, y = y+4, width = 16, height = 8, solid = t_type.solid, slope="l"}
        }
    end,
    gentleslope_top_l = function(t_type, x, y)
        return {
            {x = x, y = y-4, width = 16, height = 8, solid = t_type.solid, slope="l"},
            {x = x, y = y+4, width = 16, height = 8, solid = t_type.solid}
        }
    end,
    gentleslope_bottom_r = function(t_type, x, y)
        return {
            {x = x, y = y+4, width = 16, height = 8, solid = t_type.solid, slope="r"}
        }
    end,
    gentleslope_top_r = function(t_type, x, y)
        return {
            {x = x, y = y-4, width = 16, height = 8, solid = t_type.solid, slope="r"},
            {x = x, y = y+4, width = 16, height = 8, solid = t_type.solid}
        }
    end,

    ud_gentleslope_bottom_l = function(t_type, x, y)
        return {
            {x = x, y = y-4, width = 16, height = 8, solid = t_type.solid, slope="ud_l"}
        }
    end,
    ud_gentleslope_top_l = function(t_type, x, y)
        return {
            {x = x, y = y+4, width = 16, height = 8, solid = t_type.solid, slope="ud_l"},
            {x = x, y = y-4, width = 16, height = 8, solid = t_type.solid}
        }
    end,
    ud_gentleslope_bottom_r = function(t_type, x, y)
        return {
            {x = x, y = y-4, width = 16, height = 8, solid = t_type.solid, slope="ud_r"}
        }
    end,
    ud_gentleslope_top_r = function(t_type, x, y)
        return {
            {x = x, y = y+4, width = 16, height = 8, solid = t_type.solid, slope="ud_r"},
            {x = x, y = y-4, width = 16, height = 8, solid = t_type.solid}
        }
    end
}

---@param self player
---@return {x:number,y:number,width:number,height:number,slope:("l"|"r"|"ud_l"|"ud_r")?,solid:tile_solid}[]
local function get_overlapping_shapes(self)
    local hw, hh = self.width/2, self.height/2
    local tl_x, tl_y = self.x-hw, self.y-hh
    local br_x, br_y = self.x+hw, self.y+hh

    local t_tl_x, t_tl_y = Tile.to_tile(tl_x, tl_y)
    local t_br_x, t_br_y = Tile.to_tile(br_x, br_y)

    local result = {}
    for y = t_tl_y, t_br_y do
        for x = t_tl_x, t_br_x do
            local t = Tile.get_tile(x, y)
            local t_x, t_y = Tile.to_world(x, y)
            local shapes = tile_to_shape[t.shape](t, t_x, t_y)
            for i = 1, #shapes do
                result[#result+1] = shapes[i]
            end
        end
    end

    return result
end
---@param self player
---@param dir number
---@return number?, table?
local function get_solid_tile_fix_x(self, dir)
    if dir == 0 then return end

    local hw, hh = self.width/2, self.height/2
    local tl_x, tl_y = self.x-hw, self.y-hh
    local br_x, br_y = self.x+hw, self.y+hh

    local min_rect
    local min

    local overlap = get_overlapping_shapes(self)
    for i = 1, #overlap do
        local rect = overlap[i]
        local new_min

        local r_hw, r_hh = rect.width/2, rect.height/2
        local r_tl_x, r_tl_y = rect.x-r_hw, rect.y-r_hh
        local r_br_x, r_br_y = rect.x+r_hw, rect.y+r_hh

        if (rect.solid == "full") and (rect.slope == nil) then
            if (tl_x < r_br_x) and (br_x > r_tl_x) and (tl_y < r_br_y) and (br_y > r_tl_y) then
                if dir < 0 then new_min = (r_br_x-tl_x+col_fix_margin)*dir
                else new_min = (r_tl_x-br_x-col_fix_margin)*dir end
            end
        end

        if new_min and (new_min < (min or math.huge)) then
            min = new_min
            min_rect = rect
        end
    end

    return min and min*dir, min_rect
end
---@param self player
---@param dir number
---@return number?, table?
local function get_solid_tile_fix_y(self, dir)
    if dir == 0 then return end

    local hw, hh = self.width/2, self.height/2
    local tl_x, tl_y = self.x-hw, self.y-hh
    local br_x, br_y = self.x+hw, self.y+hh

    local min_rect
    local min

    local overlap = get_overlapping_shapes(self)
    for i = 1, #overlap do
        local rect = overlap[i]
        local new_min

        local r_hw, r_hh = rect.width/2, rect.height/2
        local r_tl_x, r_tl_y = rect.x-r_hw, rect.y-r_hh
        local r_br_x, r_br_y = rect.x+r_hw, rect.y+r_hh

        if rect.solid == "full" then
            if (tl_x < r_br_x) and (br_x > r_tl_x) and (tl_y < r_br_y) and (br_y > r_tl_y) then
                if rect.slope then
                    if (rect.slope == "ud_l") or (rect.slope == "ud_r") then
                        local y_l, y_r
                        if rect.slope == "ud_r" then
                            y_l = r_tl_y + (tl_x-r_tl_x)*(rect.height/rect.width)
                            y_r = r_tl_y + (br_x-r_tl_x)*(rect.height/rect.width)
                        elseif rect.slope == "ud_l" then
                            y_l = r_tl_y - (tl_x-r_br_x)*(rect.height/rect.width)
                            y_r = r_tl_y - (br_x-r_br_x)*(rect.height/rect.width)
                        end
                        local y = math.min(math.max(y_l, y_r), r_br_y)

                        if tl_y < y then
                            new_min = (y-tl_y-col_fix_margin)*dir
                        end
                    else
                        local y_l, y_r
                        if rect.slope == "r" then
                            y_l = r_br_y - (tl_x-r_tl_x)*(rect.height/rect.width)
                            y_r = r_br_y - (br_x-r_tl_x)*(rect.height/rect.width)
                        elseif rect.slope == "l" then
                            y_l = r_br_y + (tl_x-r_br_x)*(rect.height/rect.width)
                            y_r = r_br_y + (br_x-r_br_x)*(rect.height/rect.width)
                        end
                        local y = math.max(math.min(y_l, y_r), r_tl_y)

                        if br_y > y then
                            new_min = (y-br_y-col_fix_margin)*dir
                        end
                    end
                else
                    if dir < 0 then new_min = (r_br_y-tl_y+col_fix_margin)*dir
                    else new_min = (r_tl_y-br_y-col_fix_margin)*dir end
                end
            end
        end

        if new_min and (new_min < (min or math.huge)) then
            min = new_min
            min_rect = rect
        end
    end

    return min and min*dir, min_rect
end
local function fix_collision_x(self, stats, inp, fix, r)
    self.x = self.x + fix
    self.wall = -math.sign(self.vx)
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
end
---@param self player
local function physics_tick(self)
    local inp = input_maps[self.input_map]

    local char = characters[self.character]
    local stats = char.powerup_stats[self.powerup_state]

    local fix, r

    self.wall = 0
    self.x = self.x + self.vx
    fix, r = get_solid_tile_fix_x(self, math.sign(self.vx))
    if fix and r then
        local top, bottom = self.y-self.height/2, self.y+self.height/2
        local r_top, r_bottom = r.y-r.height/2, r.y+r.height/2
        local nudge_up, nudge_down = r_top-bottom, r_bottom-top
        if nudge_up > -stats.nudge_up then
            local old_y = self.y
            self.y = self.y+nudge_up-col_fix_margin
            local blocked = get_solid_tile_fix_x(self, math.sign(self.vx))
            if blocked then
                self.y = old_y
                fix_collision_x(self, stats, inp, fix, r)
            end
        elseif nudge_down < stats.nudge_down then
            local old_y = self.y
            self.y = self.y+nudge_down+col_fix_margin
            local blocked = get_solid_tile_fix_x(self, math.sign(self.vx))
            if blocked then
                self.y = old_y
                fix_collision_x(self, stats, inp, fix, r)
            end
        else
            fix_collision_x(self, stats, inp, fix, r)
        end
    end

    self.airtime = self.airtime + 1
    self.y = self.y + self.vy
    fix, r = get_solid_tile_fix_y(self, math.sign(self.vy))
    if fix and r then
        self.y = self.y + fix
        if fix < 0 then
            self.airtime = 0
            local new_vy = 0
            if (r.slope == "l") and (self.x-self.width/2 > r.x-r.width/2) then
                new_vy = self.vx*(r.height/r.width)
            end
            if (r.slope == "r") and (self.x+self.width/2 < r.x+r.width/2) then
                new_vy = -self.vx*(r.height/r.width)
            end
            self.vy = math.min(self.vy, new_vy)
        else
            self.vy = 0
        end
    end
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
        if not lk.isDown(inp.jump) then self.jump_timer = 0 end
        self.jump_timer = self.jump_timer - 1
        if self.jump_timer < 0 then self.falling = true end
    end

    if self.falling then self.vy = self.vy + stats.gravity elseif stats.jump_type == "gravity" then self.vy = self.vy + stats.jump_gravity end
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
