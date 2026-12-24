---@class physics_obj
---@field x number
---@field y number
---@field width number
---@field height number
---@field vx number
---@field vy number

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

---@param self physics_obj
---@return {x:number,y:number,width:number,height:number,slope:("l"|"r"|"ud_l"|"ud_r")?,solid:tile_solid}[]
local function get_overlapping_shapes(self)
    local hw, hh = self.width/2, self.height/2
    local tl_x, tl_y = self.x-hw, self.y-hh
    local br_x, br_y = self.x+hw, self.y+hh

    local t_tl_x, t_tl_y = Tile.to_tile(tl_x, tl_y)
    local t_br_x, t_br_y = Tile.to_tile(br_x, br_y)

    local t_first_x, t_first_y = Tile.to_tile(self.x, tl_y)
    local t_second_x, t_second_y = Tile.to_tile(self.x, br_y)

    local check_positions = {
        {t_first_x, t_first_y},
        {t_second_x, t_second_y}
    }

    local result = {}
    for y = t_tl_y, t_br_y do
        for x = t_tl_x, t_br_x do
            if (not ((x == t_first_x) and (y == t_first_y))) and (not ((x == t_second_x) and (y == t_second_y))) then
                check_positions[#check_positions+1] = {x, y}
            end
        end
    end

    for p_i = 1, #check_positions do
        local p = check_positions[p_i]
        local x, y = p[1], p[2]

        local t = Tile.get_tiletype(Tile.get_tile(x, y, 2))
        local t_x, t_y = Tile.to_world(x, y)
        local shapes = tile_to_shape[t.shape](t, t_x, t_y)
        for i = 1, #shapes do
            local shape = shapes[i]
            shape.t_type = t
            result[#result+1] = shape
        end
    end

    return result
end
local col_fix_margin = 0.000001
---@param self physics_obj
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
---@param self physics_obj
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
local function fix_collision_x(self, move, fix, r, data)
    self.x = self.x + fix
    self.vx = 0
    data.collision_x(self, move, fix, r)
end

---@class physics_tick_data
---@field nudge_up number
---@field nudge_down number
---@field slope_physics boolean
---@field pre_move_x fun(self: physics_obj, move: number): number?
---@field pre_move_y fun(self: physics_obj, move: number): number?
---@field collision_x fun(self: physics_obj, move: number, fix: number, rect: {x:number,y:number,width:number,height:number,slope:("l"|"r"|"ud_l"|"ud_r")?,solid:tile_solid,t_type:tiletype?})
---@field collision_y fun(self: physics_obj, move: number, fix: number, rect: {x:number,y:number,width:number,height:number,slope:("l"|"r"|"ud_l"|"ud_r")?,solid:tile_solid,t_type:tiletype?}, slope: number)

---@param self physics_obj
---@param data physics_tick_data
function Physics_tick(self, data)
    local fix, r

    local move_x = data.pre_move_x(self, self.vx) or self.vx
    self.x = self.x + move_x
    fix, r = get_solid_tile_fix_x(self, math.sign(move_x))
    if fix and r then
        local top, bottom = self.y-self.height/2, self.y+self.height/2
        local r_top, r_bottom = r.y-r.height/2, r.y+r.height/2
        local nudge_up, nudge_down = r_top-bottom, r_bottom-top
        if nudge_up > -data.nudge_up then
            local old_y = self.y
            self.y = self.y+nudge_up-col_fix_margin
            local blocked = get_solid_tile_fix_x(self, math.sign(move_x))
            if blocked then
                self.y = old_y
                fix_collision_x(self, move_x, fix, r, data)
            end
        elseif nudge_down < data.nudge_down then
            local old_y = self.y
            self.y = self.y+nudge_down+col_fix_margin
            local blocked = get_solid_tile_fix_x(self, math.sign(move_x))
            if blocked then
                self.y = old_y
                fix_collision_x(self, move_x, fix, r, data)
            end
        else
            fix_collision_x(self, move_x, fix, r, data)
        end
    end

    local move_y = data.pre_move_y(self, self.vy) or self.vy
    self.y = self.y + move_y
    fix, r = get_solid_tile_fix_y(self, math.sign(move_y))
    if fix and r then
        self.y = self.y + fix
        local slope = 0
        if fix < 0 then
            local new_vy = 0
            if (r.slope == "l") and (self.x-self.width/2 > r.x-r.width/2) then slope = r.height/r.width end
            if (r.slope == "r") and (self.x+self.width/2 < r.x+r.width/2) then slope = -r.height/r.width end
            new_vy = move_x*slope
            if not data.slope_physics then new_vy = math.max(new_vy, 0) end
            self.vy = math.min(self.vy, new_vy)
        else
            self.vy = 0
        end
        data.collision_y(self, move_y, fix, r, slope)
    end
end
---@param a {x:number,y:number,width:number,height:number}
---@param b {x:number,y:number,width:number,height:number}
---@return boolean
function Aabb(a, b)
    local ahw, ahh, bhw, bhh = a.width/2, a.height/2, b.width/2, b.height/2
    local ax, ay, bx, by = a.x, a.y, b.x, b.y
    local al, ar, at, ab, bl, br, bt, bb = ax-ahw, ax+ahw, ay-ahh, ay+ahh, bx-bhw, bx+bhw, by-bhh, by+bhh

    return (al<br) and (ar>bl) and (at<bb) and (ab>bt)
end