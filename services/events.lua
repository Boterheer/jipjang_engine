---@class run_draw_data The draw events!!
---@field background {[1]: hook<nil, nil>, [2]: hook<nil, nil>} Draw on the background layers.
---@field middleground {[1]: hook<nil, nil>, [2]: hook<nil, nil>, [3]: hook<nil, nil>, [4]: hook<nil, nil>} Middle ground layers
---@field foreground {[1]: hook<nil, nil>, [2]: hook<nil, nil>} Foreground!!

---@class run_uidraw_data The draw events!! This time for the UI.
---@field [1] hook<nil, nil>
---@field [2] hook<nil, nil>
---@field [3] hook<nil, nil>
---@field [4] hook<nil, nil>

---@class run The events that run the game!
---@field load hook<nil, nil> Run when the game starts.
---@field tick hook<nil, nil> Run every tick.
---@field draw run_draw_data Run every render tick.
---@field ui_draw run_uidraw_data Run every render tick, camera transformations ignored.
local run = {
    load = Hook.new(),
    tick = Hook.new(),
    draw = {
        background = {
            Hook.new(),
            Hook.new()
        },
        middleground = {
            Hook.new(),
            Hook.new(),
            Hook.new(),
            Hook.new(),
            Hook.new(),
            Hook.new()
        },
        foreground = {
            Hook.new(),
            Hook.new()
        }
    },
    ui_draw = {
        Hook.new(),
        Hook.new(),
        Hook.new(),
        Hook.new()
    }
}

function love.load()
    run.load:fire()
    run.load:fire_entity()
end
local accum = 0
local fps = 120
local tarDt = 1/fps
local timescale = 1
---Sets the target fps
---@param new number The new fps
function run.set_fps(new)
    fps = new
    tarDt = 1/fps
end
---Sets the time scale
---@param scale number The time scale
function run.set_timescale(scale)
    timescale = scale
end
function love.update(dt)
    accum = accum + dt
    local scaledDt = tarDt/timescale
    while accum > scaledDt do
        accum = accum - scaledDt
        run.tick:fire()
        run.tick:fire_entity()
        Input.tick()
    end
end
local lg = love.graphics
function love.draw()
    Graphics.begin_drawing()
    lg.translate(480, 270)
    lg.scale(2)
    lg.push()
    local cam = Graphics.camera
    local c_pos, c_rot, c_scale = cam:unpack()
    lg.translate(-c_pos.x, -c_pos.y)
    lg.rotate(-c_rot)
    lg.scale(c_scale.x, c_scale.y)
    local draw = run.draw
    for i = 1, #draw.background do
        Graphics.set_layer("background", i)
        lg.clear()
        draw.background[i]:fire()
        draw.background[i]:fire_entity()
    end
    for i = 1, #draw.middleground do
        Graphics.set_layer("middleground", i)
        lg.clear()
        draw.middleground[i]:fire()
        draw.middleground[i]:fire_entity()
    end
    for i = 1, #draw.foreground do
        Graphics.set_layer("foreground", i)
        lg.clear()
        draw.foreground[i]:fire()
        draw.foreground[i]:fire_entity()
    end
    lg.pop()
    Graphics.set_layer("ui", 1)
    local uidraw = run.ui_draw
    for i = 1, #uidraw do
        uidraw[i]:fire()
        uidraw[i]:fire_entity()
    end
    Graphics.end_drawing()
end

return run