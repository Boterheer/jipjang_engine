local yml = require("libraries.tinyyaml")

---@class graphicslib The nice graphics library.
---@field camera transform The camera transform!!
local graphics = {}
graphics.camera = Transform.identity()

local lg = love.graphics
local lf = love.filesystem
lg.setDefaultFilter("nearest", "nearest")
lg.setLineStyle("rough")

local images = {}

local graphics_width = 1920
local graphics_height = 1080
local h_graphics_width = graphics_width/2
local h_graphics_height = graphics_height/2
local width, height = lg.getDimensions()
local centerX, centerY = width/2, height/2
local graphics_scale = math.min(
    width/graphics_width,
    height/graphics_height
)
function love.resize(w, h)
    width, height = w, h
    centerX, centerY = width/2, height/2
    graphics_scale = math.min(
        width/graphics_width,
        height/graphics_height
    )
end

local layers = {
    background = {
        lg.newCanvas(graphics_width, graphics_height),
        lg.newCanvas(graphics_width, graphics_height)
    },
    middleground = {
        lg.newCanvas(graphics_width, graphics_height),
        lg.newCanvas(graphics_width, graphics_height),
        lg.newCanvas(graphics_width, graphics_height),
        lg.newCanvas(graphics_width, graphics_height),
        lg.newCanvas(graphics_width, graphics_height),
        lg.newCanvas(graphics_width, graphics_height)
    },
    foreground = {
        lg.newCanvas(graphics_width, graphics_height),
        lg.newCanvas(graphics_width, graphics_height)
    },
    ui = {
        lg.newCanvas(graphics_width, graphics_height),
        lg.newCanvas(graphics_width, graphics_height),
        lg.newCanvas(graphics_width, graphics_height),
        lg.newCanvas(graphics_width, graphics_height)
    }
}

---@alias graphics_layer
---| "background"
---| "middleground"
---| "foreground"
---| "ui"

---Set the graphics layer.
---@param layer graphics_layer -<p>The actual layer.</p>WARNING: You CAN use the ui layer in normal draw, and other layers in ui_draw, but I recommend just sticking with the usual architecture.
---@param id integer The layer id, for example background 1, middleground 4 etc.
function graphics.set_layer(layer, id)
    lg.setCanvas(layers[layer][id])
end

---You generally don't need this, since the jipjang engine already does this for you. How nice!
function graphics.begin_drawing()
    lg.push()
    for _, ly in pairs(layers) do for i = 1, #ly do
        lg.setCanvas(ly[i])
        lg.clear()
    end end
    lg.setCanvas(layers.middleground[1])
end
---Same with begin_drawing.
function graphics.end_drawing()
    lg.setCanvas()
    lg.pop()
    lg.setBlendMode("alpha", "premultiplied")
    local ly = layers.background
    for i = 1, #ly do
        lg.draw(ly[i], centerX, centerY, 0, graphics_scale, graphics_scale, h_graphics_width, h_graphics_height)
    end
    ly = layers.middleground
    for i = 1, #ly do
        lg.draw(ly[i], centerX, centerY, 0, graphics_scale, graphics_scale, h_graphics_width, h_graphics_height)
    end
    ly = layers.foreground
    for i = 1, #ly do
        lg.draw(ly[i], centerX, centerY, 0, graphics_scale, graphics_scale, h_graphics_width, h_graphics_height)
    end
    ly = layers.ui
    for i = 1, #ly do
        lg.draw(ly[i], centerX, centerY, 0, graphics_scale, graphics_scale, h_graphics_width, h_graphics_height)
    end
    lg.setBlendMode("alpha", "alphamultiply")
end

---Please call this once per image on mod load. DON'T CALL THIS IN A TICK EVENT!!
---When making a resource pack mod, you can use this on other mods like so:
---pass othermod and "othermod replace asset" to replace assets!!!
---Saves so much RAM. I love myself.
---@param mod mod Pass the mod, please.
---@param id string Pass the identifier, please.
---@param path string The path to the image
function graphics.register_image(mod, id, path)
    local self = {}
    local data = yml.parse(lf.read(mod.name.."/assets/"..path..".image.yml"))
    self.origin = data.origin or { x = 0, y = 0}
    self.image = lg.newImage("jipjang/assets/"..(data.path or path)..".png")
    images[mod:register(id)] = self
end
---Sets the draw color.
---@param color color? Defaults to white.
function graphics.set_color(color)
    if not color then return lg.setColor(1, 1, 1, 1) end
    lg.setColor(color.r/255, color.g/255, color.b/255, color.a/255)
end
---Render an image to the screen! Only on the current layer, by the way.
---@param image_id mod_register Use some mod registers or sum shi
---@param at transform Where to draw?
function graphics.draw_image(image_id, at)
    local img = images[image_id]
    local pos, rot, scale = at.position, at.rotation, at.scale
    lg.draw(img.image, pos.x, pos.y, rot, scale.x, scale.y, img.origin.x, img.origin.y)
end
---Clear the entire screen of only the current layer.
---@param color color
function graphics.clear(color)
    lg.clear(color.r/255, color.g/255, color.b/255, color.a/255)
end

return graphics