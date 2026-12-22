local lg = love.graphics

lg.setDefaultFilter("nearest", "nearest")
lg.setLineStyle("rough")

---Returns the sign of `x`
---@param x number
---@return integer
function math.sign(x)
    return x > 0 and 1 or x < 0 and -1 or 0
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

require("entity")
require("tilemap")
require("physics")
require("player")

local lf = love.filesystem

local level

---@type player
local focus
function love.load()
    Tile.clear(32, 32)
    level = lf.read("level")
    if level then Tile.load_string(level) end

    focus = Player.new(32, 32, 1, 1)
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

---@type number
local brush = 2
---@type number
local brush_set = 1
---@type number
local layer = 2
function love.update()
    update_mouse_pos()

    if in_editor then
        local ax, ay = btoint[lk.isDown("d")]-btoint[lk.isDown("a")], btoint[lk.isDown("s")]-btoint[lk.isDown("w")]
        local speed = lk.isDown("lshift") and 3 or 1
        Camera.x, Camera.y = Camera.x+ax*speed, Camera.y+ay*speed
        focus.x, focus.y = Camera.x, Camera.y

        local ts = Tile.get_tileset(brush_set)
        local gmx, gmy = Tile.to_tile(World_mouse_x, World_mouse_y)
        if lm.isDown(1) then
            Tile.set_tile(gmx, gmy, layer, ts[brush])
        end
        if lm.isDown(2) then
            for _ = 1, 6 do
                Tile.set_tile(gmx, gmy, layer, Tile.get_tileset(1)[1])
            end
        end
        if lm.isDown(3) then
            local try_pick = Tile.get_tile(gmx, gmy, layer)
            if (try_pick.set.index == 1) and (try_pick.index == 1) then
                for l = 5, 0, -1 do
                    local t = Tile.get_tile(gmx, gmy, l)
                    if (t.set.index ~= 1) or (t.index ~= 1) then brush = t.index brush_set = t.set.index break end
                end
            else
                brush = try_pick.index
                brush_set = try_pick.set.index
            end
            layer = Tile.get_tileset(brush_set)[brush].layer
        end
    else
        Entity.update()
        Player.update()

        Camera.x, Camera.y = focus.x, focus.y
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
            Entity.draw()
            Player.draw()
        lg.pop()

        if in_editor then
            local ts = Tile.get_tileset(brush_set)
            local t = ts[brush]
            lg.draw(t.override_image or ts.image, t.quad, Mouse_x, Mouse_y, 0, 1, 1, ts.tile_size/2, ts.tile_size/2)
        end

        lg.setCanvas()
    lg.pop()
    lg.draw(c, h_win_w, h_win_h, 0, scale, scale, 480, 270)
end

local lw = love.window
function love.keypressed(key, _, is_repeat)
    if is_repeat then return end

    local num_key = tonumber(key)
    if num_key then
        brush_set = Tile.get_tileset(num_key) and num_key or brush_set
        if brush_set == 1 then brush = 2 else brush = 1 end
    end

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
        end
    end
    if key == "f" then
        Entity.summon(1, focus.x, focus.y, 0, 1, 1)
    end
end

function love.wheelmoved(_, y)
    local min = brush_set == 1 and 2 or 1
    local ts = Tile.get_tileset(brush_set)
    brush = brush + y
    if brush < min then brush = #ts end
    if brush > #ts then brush = min end
    layer = ts[brush].layer
end

function love.quit()
    lf.write("level", level)
end

function love.run()
---@diagnostic disable-next-line: redundant-parameter
	love.load(love.arg.parseGameArguments(arg), arg)

    local accumulator = 0
    local tarDT = 1/240

	-- We don't want the first frame's dt to include time taken by love.load.
	love.timer.step()

	local dt = 0

	-- Main loop time.
	return function()
		-- Update dt
		dt = love.timer.step()

        -- Ensure update and draw stay in sync
        accumulator = accumulator + dt
        while accumulator > tarDT do
            accumulator = accumulator - tarDT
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

		love.timer.sleep(0.0001)
	end
end
