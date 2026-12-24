local lg = love.graphics

lg.setDefaultFilter("nearest", "nearest")
lg.setLineStyle("rough")

---Returns the sign of `x`
---@param x number
---@return integer
function math.sign(x)
    return x > 0 and 1 or x < 0 and -1 or 0
end
---Returns `min` if `x` is less than `min`, `max` if `x` is greater than `max`, or `x`.
---@param x number
---@param min number
---@param max number
---@return number
function math.clamp(x, min, max)
    return x < min and min or x > max and max or x
end

---@type integer
Tick_rate = 240
---@type number
Time = 0
---@type number
Mouse_x = 0
---@type number
Mouse_y = 0
---@type number
World_mouse_x = 0
---@type number
World_mouse_y = 0

---@type {x: number, y: number, rotation: number, zoom: number}
Camera = {
    x = 0,
    y = 0,
    rotation = 0,
    zoom = 1
}

require("src.systems.particle")
require("src.entity.entity")
require("src.tiles.tilemap")
require("src.systems.physics")
require("src.player.player")

local lf = love.filesystem

local level

---@type player
local focus
function love.load()
    Tile.clear(128, 80)
    level = lf.read("level")
    if level then Tile.load_string(level) end

    focus = Player.new(16*2, 16*74, 1, 2)
end

local c = lg.newCanvas(960, 540)
local win_w, win_h = lg.getDimensions()
local h_win_w, h_win_h = win_w/2, win_h/2
local scale = math.min(
    win_w/960,
    win_h/540
)
function love.resize(w, h)
    win_w, win_h = w, h
    h_win_w, h_win_h = win_w/2, win_h/2
    scale = math.min(
        win_w/960,
        win_h/540
    )
end

local lm = love.mouse
local function update_mouse_pos()
    local mx, my = lm.getPosition()
    mx, my = mx-h_win_w, my-h_win_h
    mx, my = mx/scale, my/scale
    mx, my = mx/2, my/2
    if mx > 240 then mx = 240 end
    if mx < -240 then mx = -240 end
    if my > 135 then my = 135 end
    if my < -135 then my = -135 end
    Mouse_x = mx
    Mouse_y = my
    World_mouse_x = mx+Camera.x
    World_mouse_y = my+Camera.y
end

update_mouse_pos()

local lk = love.keyboard
local btoint = {[true]=1,[false]=0}

local in_editor = true
function Is_in_editor()
    return in_editor
end

local function clamp_camera()
    local map_w, map_h = Tile.get_size()
    Camera.x, Camera.y = math.clamp(Camera.x, 240-8, map_w*16-240-8), math.clamp(Camera.y, 135-8, map_h*16-135-8)
end

---@type number
local brush = 2
---@type number
local layer = 2
function love.update()
    update_mouse_pos()

    if in_editor then
        local ax, ay = btoint[lk.isDown("d")]-btoint[lk.isDown("a")], btoint[lk.isDown("s")]-btoint[lk.isDown("w")]
        local speed = lk.isDown("lshift") and 3 or 1
        focus.x, focus.y = focus.x+ax*speed, focus.y+ay*speed
        Camera.x, Camera.y = focus.x, focus.y

        local gmx, gmy = Tile.to_tile(World_mouse_x, World_mouse_y)
        if lm.isDown(1) then
            Tile.set_tile(gmx, gmy, layer, brush)
        end
        if lm.isDown(2) then
            for l = 0, 5 do
                Tile.set_tile(gmx, gmy, l, 1)
            end
        end
        if lm.isDown(3) then
            local try_pick = Tile.get_tile(gmx, gmy, layer)
            if try_pick == 1 then
                for l = 5, 0, -1 do
                    local t = Tile.get_tile(gmx, gmy, l)
                    if t ~= 1 then brush = t break end
                end
            else
                brush = try_pick
            end
            layer = Tile.get_tiletype(brush).layer
        end
    else
        Player.update()
        Entity.update()

        local o_cam_x = Camera.x
        Camera.x, Camera.y = focus.x, focus.y
        clamp_camera()
        local cam_move = Camera.x-o_cam_x
        if cam_move ~= 0 then
            local dir = math.sign(cam_move)
            local spawn_dist = 240 + 16*4
            local o_bound = Tile.to_tile(o_cam_x+spawn_dist*dir, 0)
            local bound = Tile.to_tile(Camera.x+spawn_dist*dir, 0)
            if o_bound ~= bound then
                local row = Tile.get_entity_row(bound)
                if row then
                    for i = 1, #row do
                        local data = row[i]
                        if not Entity.get_tile_occupied(data.tile) then
                            Entity.summon(data.ent, data.x, data.y, 0, 1, 1, data.tile)
                        end
                    end
                end
            end
        end
    end
end

local bg = lg.newImage("assets/backgrounds/jipjang_engine/background.png")
function love.draw()
    lg.push()
        lg.setCanvas(c)
        lg.clear()
        lg.translate(480, 270)
        lg.scale(2)

        lg.draw(bg, -480, -270)

        lg.push()
            lg.translate(-math.floor(Camera.x), -math.floor(Camera.y))
            lg.rotate(-Camera.rotation)
            lg.scale(Camera.zoom)

            Tile.draw()
            Draw_particles()
            Entity.draw()
            Player.draw()
        lg.pop()

        if in_editor then
            local t = Tile.get_tiletype(brush)
            lg.draw(t.image, t.quad, Mouse_x, Mouse_y, 0, t.scale_x, t.scale_y, t.quad_width/2, t.quad_height/2)
        end

        lg.setCanvas()
    lg.pop()
    lg.draw(c, h_win_w, h_win_h, 0, scale, scale, 480, 270)
end

function Restart_level()
    local players = Player.get_players()
    for i = 1, #players do
        Player.reset(players[i])
    end
    Camera.x, Camera.y = focus.x, focus.y
    clamp_camera()

    Entity.clear()
    local cam_l, cam_r = Tile.to_tile(Camera.x-240-16*6, Camera.x+240+16*6)
    for x = cam_l, cam_r do
        local row = Tile.get_entity_row(x)
        if row then
            for i = 1, #row do
                local data = row[i]
                if not Entity.get_tile_occupied(data.tile) then
                    Entity.summon(data.ent, data.x, data.y, 0, 1, 1, data.tile)
                end
            end
        end
    end
end

local lw = love.window
function love.keypressed(key, _, is_repeat)
    if is_repeat then return end

    if key == "f11" then
        lw.setFullscreen(not lw.getFullscreen())
    end
    if key == "e" then
        in_editor = not in_editor
        if in_editor then
            if level then Tile.load_string(level) end
            Entity.clear()
        else
            level = Tile.save_string()
            Tile.load_entity_rows()
            local players = Player.get_players()
            for i = 1, #players do
                local ply = players[i]
                ply.x_start, ply.y_start = ply.x, ply.y
            end
            Restart_level()
        end
    end
end

function love.wheelmoved(_, y)
    local amt = Tile.get_tiletype_amount()
    brush = brush + y
    if brush < 2 then brush = amt end
    if brush > amt then brush = 2 end
    layer = Tile.get_tiletype(brush).layer
end

function love.quit()
    if in_editor then level = Tile.save_string() end
    lf.write("level", level)
end

function love.run()
---@diagnostic disable-next-line: redundant-parameter
	love.load(love.arg.parseGameArguments(arg), arg)

    local accumulator = 0
    local tar_dt = 1/240

	-- We don't want the first frame's dt to include time taken by love.load.
	love.timer.step()

	local dt = 0

	-- Main loop time.
	return function()
		-- Update dt
		dt = love.timer.step()

        -- Ensure update and draw stay in sync
        accumulator = accumulator + dt
        if accumulator > tar_dt then
            accumulator = accumulator - tar_dt

            -- Avoid "catching up"
			if accumulator >= tar_dt then
				accumulator = 0
			end

            Time = Time + 1

            -- Process events.
            love.event.pump()
            for name, a,b,c,d,e,f in love.event.poll() do
                if name == "quit" then
                    if not love.quit or not love.quit() then
                        return a or 0
                    end
                end
                love.handlers[name](a,b,c,d,e,f)
            end

            -- Call update and draw
            love.update()

            love.graphics.origin()
            love.graphics.clear(love.graphics.getBackgroundColor())

            love.draw()

            love.graphics.present()
        end

		love.timer.sleep(0.001)
	end
end
