---@class particle_emitter
---@field image userdata
---@field quad userdata
---@field lifetime number?
---@field ox number?
---@field oy number?
---@field vx number?
---@field vy number?
---@field gravity number?
---@field rotate number?

---@type particle[]
local particles = {}

---@param emitter particle_emitter
function Emit_particle(emitter, x, y, r, sx, sy)
    ---@class particle
    local self = {
        emitter = emitter,

        image = emitter.image,
        quad = emitter.quad,

        ox = emitter.ox or 0, oy = emitter.oy or 0,

        lifetime = emitter.lifetime,

        x = x, y = y,
        vx = emitter.vx or 0, vy = emitter.vy or 0,
        rotate = emitter.rotate or 0,
        gravity = emitter.gravity or 0,
        r = r or 0,
        sx = sx or 1, sy = sy or 0
    }
    particles[#particles+1] = self
end

local lg = love.graphics
function Draw_particles()
    for i = #particles, 1, -1 do
        local self = particles[i]

        if self.lifetime then
            self.lifetime = self.lifetime - 1
            if self.lifetime < 0 then table.remove(particles, i) goto continue end
        end

        if self.gravity then
            self.vy = self.vy + self.gravity
        end

        self.x, self.y = self.x + self.vx, self.y + self.vy
        self.r = self.r + self.rotate

        local bound = Tile.get_lower_bound()
        if self.y > bound then table.remove(particles, i) goto continue end

        lg.draw(self.image, self.quad, self.x, self.y, self.r, self.sx, self.sy, self.ox, self.oy)

        ::continue::
    end
end