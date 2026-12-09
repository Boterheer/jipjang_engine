local lk = love.keyboard
lk.setKeyRepeat(true)

---A key on the keyboard.
---@alias keyboardkey
---| "a"
---| "b"
---| "c"
---| "d"
---| "e"
---| "f"
---| "g"
---| "h"
---| "i"
---| "j"
---| "k"
---| "l"
---| "m"
---| "n"
---| "o"
---| "p"
---| "q"
---| "r"
---| "s"
---| "t"
---| "u"
---| "v"
---| "w"
---| "x"
---| "y"
---| "z"
---| "0"
---| "1"
---| "2"
---| "3"
---| "4"
---| "5"
---| "6"
---| "7"
---| "8"
---| "9"
---| "space"
---| "\""
---| "'"
---| ","
---| "-"
---| "."
---| "/"
---| ";"
---| "="
---| "["
---| "\\"
---| "]"
---| "`"
---| "up"
---| "down"
---| "left"
---| "right"
---| "home"
---| "end"
---| "pageup"
---| "pagedown"
---| "insert"
---| "backspace"
---| "tab"
---| "return"
---| "delete"
---| "f1"
---| "f2"
---| "f3"
---| "f4"
---| "f5"
---| "f6"
---| "f7"
---| "f8"
---| "f9"
---| "f10"
---| "f11"
---| "f12"
---| "f13"
---| "f14"
---| "f15"
---| "f16"
---| "f17"
---| "f18"
---| "numlock"
---| "capslock"
---| "scrolllock"
---| "rshift"
---| "lshift"
---| "rctrl"
---| "lctrl"
---| "ralt"
---| "lalt"
---| "lgui"
---| "rgui"
---| "menu"
---| "escape"
---| "kp0"
---| "kp1"
---| "kp2"
---| "kp3"
---| "kp4"
---| "kp5"
---| "kp6"
---| "kp7"
---| "kp8"
---| "kp9"
---| "kp."
---| "kp/"
---| "kp*"
---| "kp-"
---| "kp+"
---| "kpenter"
---| "kp,"
---| "kp="

---@class key_pressed_event_context The data sent to a key_pressed hook.
---@field key keyboardkey The key that was pressed.
---@field is_repeat boolean Whether it's a repeat or not.

---@class key_released_event_context The data sent to a key_released hook.
---@field key keyboardkey The key that was pressed.

---@class inputlib Input input input input
---@field key_pressed hook<key_pressed_event_context, nil>
---@field key_released hook<key_released_event_context, nil>
local input = {}
input.key_pressed = Hook:new()
input.key_released = Hook:new()

local pressed = {}
local released = {}
local held = {}

local lw = love.window
local is_fullscreen = false
function love.keypressed(key, _, is_repeat)
    if is_repeat then return end
    if key == "f11" then
        is_fullscreen = not is_fullscreen
        lw.setFullscreen(is_fullscreen)
    end
    pressed[key] = true
    held[key] = true
    input.key_pressed:fire_entity({
        is_repeat = is_repeat,
        key = key
    })
end
function love.keyreleased(key)
    released[key] = true
    held[key] = nil
    input.key_released:fire_entity({
        key = key
    })
end

---Returns `true` if `key` was pressed this tick.
---@param key keyboardkey
---@return boolean
function input.is_key_pressed(key)
    return pressed[key] or false
end
---Returns `true` if `key` was released this tick.
---@param key keyboardkey
---@return boolean
function input.is_key_released(key)
    return released[key] or false
end
---Returns `true` if `key` is held this tick.
---@param key keyboardkey
---@return boolean
function input.is_key_held(key)
    return held[key] or false
end
local btoint = {[true]=1,[false]=0}
---Returns [-1,1] depending on what keys are *held*.
---@param positive keyboardkey
---@param negative keyboardkey
---@return integer
function input.get_axis(negative, positive)
    return btoint[held[positive] or false]-btoint[held[negative] or false]
end
---Returns a vector that depends on what keys are *held*.
---@param neg_x keyboardkey
---@param pos_x keyboardkey
---@param neg_y keyboardkey
---@param pos_y keyboardkey
---@param normalize boolean?
---@return vec2
function input.get_vector(neg_x, pos_x, neg_y, pos_y, normalize)
    local v = Vec2.new(
        input.get_axis(neg_x, pos_x),
        input.get_axis(neg_y, pos_y)
    )
    if normalize then v:normalize() end
    return v
end

---You don't need to call this.
function input.tick()
    pressed = {}
    released = {}
end

return input