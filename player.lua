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
    local self = {
        character = char_i,
        input_map = input_i,
        powerup_state = "small",
        x = x,
        y = y
    }

    players[#players+1] = self
    return self
end

local lk = love.keyboard
local btoint = {[true]=1,[false]=0}

---@param self player
local function update_player(self)
    local inp = input_maps[self.input_map]

    local ax = btoint[lk.isDown(inp.right)]-btoint[lk.isDown(inp.left)]
    local ay = btoint[lk.isDown(inp.down)]-btoint[lk.isDown(inp.up)]

    local t

    self.x = self.x + ax*0.8
    t = Tile.get_tile(Tile.to_tile(self.x, self.y))
    if t.solid == "full" then self.x = self.x - ax*0.8 end
    self.y = self.y + ay*0.8
    t = Tile.get_tile(Tile.to_tile(self.x, self.y))
    if t.solid == "full" then self.y = self.y - ay*0.8 end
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
