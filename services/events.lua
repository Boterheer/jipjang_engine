---@class run The events that run the game!
---@field load hook<nil, nil> Run when the game starts.
---@field tick hook<nil, nil> Run every tick.
---@field draw hook<nil, nil> Run every render tick.
---@field ui_draw hook<nil, nil> Run every render tick, camera transformations ignored.
local run = {
    load = Hook.new(),
    tick = Hook.new(),
    draw = Hook.new(),
    ui_draw = Hook.new()
}

function love.load()
    run.load:fire()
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
        Input.tick()
    end
end
local lg = love.graphics
function love.draw()
    Graphics.begin_drawing()
    lg.translate(960, 540)
    lg.scale(4)
    lg.push()
    local cam = Graphics.camera
    local c_pos, c_rot, c_scale = cam:unpack()
    lg.translate(-c_pos.x, -c_pos.y)
    lg.rotate(-c_rot)
    lg.scale(c_scale.x, c_scale.y)
    run.draw:fire()
    lg.pop()
    Graphics.set_layer("ui", 1)
    run.ui_draw:fire()
    Graphics.end_drawing()
end

return run