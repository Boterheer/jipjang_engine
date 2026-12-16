local lg = love.graphics

lg.setDefaultFilter("nearest", "nearest")
lg.setLineStyle("rough")

---@type integer
Tick_rate = 240
---@type number
Time = 0
---@type number
Mouse_x = 0
---@type number
Mouse_y = 0

require("tilemap")

function love.load()
    Tile.clear(32, 32)
    local ts = Tile.get_tileset(1)
    local ts2 = Tile.get_tileset(2)
    Tile.set_tile(0, 0, ts[2])
    Tile.set_tile(2, 0, ts2[1])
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
end

update_mouse_pos()

local x, y = 0, 0
function love.update()
    update_mouse_pos()

    local ts = Tile.get_tileset(1)
    local gmx, gmy = Tile.to_tile(Mouse_x, Mouse_y)
    x, y = Tile.to_world(gmx, gmy)
    if lm.isDown(1) then
        Tile.set_tile(gmx, gmy, ts[2])
    end
end

function love.draw()
    lg.push()
    lg.setCanvas(c)
    lg.clear()
    lg.translate(480, 270)
    lg.scale(2)
    Tile.draw()
    lg.circle("fill", x, y, 8)
    lg.setCanvas()
    lg.pop()
    lg.draw(c, h_win_w, h_win_h, 0, scale, scale, 480, 270)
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
