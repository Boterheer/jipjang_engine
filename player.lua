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

                move_type = "static",
                move_speed = 0.3,
                run_speed = 0.8,
                can_control_in_air = false,

                jump_type = "gravity",
                jump_force = 0.8,
                jump_boost = 0.4,
                jump_gravity = 0.01,

                gravity = 0.02,
                max_fall_speed = 2,

                stop_on_wall = true,
                wall_bounce = 1,
                wall_bounceup_static = 1,
                wall_bounce_recharge_jump = true,

                wall_bounce_nojump_modifier = true,
                wall_bounce_nojump = 0,
                wall_bounceup_nojump_static = 0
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

---@param self player
---@return tiletype[]
local function get_overlapping_tiles(self)
    local hw, hh = self.width/2, self.height/2
    local tl_x, tl_y = self.x-hw, self.y-hh
    local br_x, br_y = self.x+hw, self.y+hh

    local t_tl_x, t_tl_y = Tile.to_tile(tl_x, tl_y)
    local t_br_x, t_br_y = Tile.to_tile(br_x, br_y)

    local result = {}
    for y = t_tl_y, t_br_y do
        for x = t_tl_x, t_br_x do
            result[#result+1] = Tile.get_tile(x, y)
        end
    end

    return result
end
---@param self player
---@param dir number
---@return number|false
local function get_solid_tile_fix_x(self, dir)
    if dir == 0 then return false end

    local hw = self.width/2

    local overlap = get_overlapping_tiles(self)
    for i = 1, #overlap do
        local t = overlap[i]
        if t.solid == "full" then
            local bound = self.x+hw*dir
            local mod16 = (bound+8)%16
            if dir < 0 then return 16-mod16+col_fix_margin end
            return -mod16-col_fix_margin
        end
    end

    return false
end
---@param self player
---@param dir number
---@return number|false
local function get_solid_tile_fix_y(self, dir)
    if dir == 0 then return false end

    local hh = self.height/2

    local overlap = get_overlapping_tiles(self)
    for i = 1, #overlap do
        local t = overlap[i]
        if t.solid == "full" then
            local bound = self.y+hh*dir
            local mod16 = (bound+8)%16
            if dir < 0 then return 16-mod16+col_fix_margin end
            return -mod16-col_fix_margin
        end
    end

    return false
end
---@param self player
local function physics_tick(self)
    local inp = input_maps[self.input_map]

    local char = characters[self.character]
    local stats = char.powerup_stats[self.powerup_state]

    local fix

    self.wall = 0
    self.x = self.x + self.vx
    fix = get_solid_tile_fix_x(self, math.sign(self.vx))
    if fix then
        self.x = self.x + fix
        self.wall = -math.sign(self.vx)
        if stats.stop_on_wall then
            local nojump = stats.wall_bounce_nojump_modifier and (not lk.isDown(inp.jump))

            local bounce = nojump and stats.wall_bounce_nojump or stats.wall_bounce
            local bounceup_static = nojump and stats.wall_bounceup_nojump_static or stats.wall_bounceup_static
            local bounceup = nojump and stats.wall_bounceup_nojump or stats.wall_bounceup

            self.vx = bounce and -self.vx * bounce or 0
            self.vy = bounceup_static and -bounceup_static or bounceup and self.vy - bounceup or self.vy
            if stats.wall_bounce_recharge_jump and (not nojump) then
                self.jump_timer = stats.jump_time or -1
                self.airtime = math.huge
                self.falling = false
                self.buffered_jump = false
            end
        end
    end

    self.airtime = self.airtime + 1
    self.y = self.y + self.vy
    fix = get_solid_tile_fix_y(self, math.sign(self.vy))
    if fix then
        self.y = self.y + fix
        if self.vy > 0 then
            self.airtime = 0
        end
        self.vy = 0
    end
end
---@param self player
local function update_player(self)
    local inp = input_maps[self.input_map]

    local ax = btoint[lk.isDown(inp.right)]-btoint[lk.isDown(inp.left)]
    local ay = btoint[lk.isDown(inp.down)]-btoint[lk.isDown(inp.up)]

    local char = characters[self.character]
    local stats = char.powerup_stats[self.powerup_state]

    if stats.can_control_in_air or (self.airtime < stats.coyotetime) then
        local speed = lk.isDown(inp.run) and stats.run_speed or stats.move_speed
        if stats.move_type == "static" then self.vx = ax*speed end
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
        self.vx = self.vx + ax*stats.jump_boost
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
