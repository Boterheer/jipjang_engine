---@param t fun(data: tiletype_data)
return function(t)
    local lg = love.graphics
    local images = {
        jipjang_engine = lg.newImage("assets/tilesets/jipjang_engine/tiles.png"),
        jipjang_engine_32 = lg.newImage("assets/tilesets/jipjang_engine/tilesx32.png"),

        sma4_bricks = lg.newImage("assets/tilesets/sma4/bricks.png")
    }

    t { -- AIR
        image = images.jipjang_engine,
        quad_x = 18*0, quad_y = 18*0,
        solid = "none"
    }

    t { -- TEST BLOCK TOP
        image = images.jipjang_engine,
        quad_x = 18*1, quad_y = 18*0
    }
    t { -- TEST BLOCK BOTTOM
        image = images.jipjang_engine,
        quad_x = 18*2, quad_y = 18*0
    }
    t { -- TEST BLOCK32
        image = images.jipjang_engine_32,
        quad_x = 34*0, quad_y = 34*0, quad_width = 32, quad_height = 32,
        scale_x = 0.5, scale_y = 0.5
    }

    --#region GRASS BLOCKS
    --#region TOP
    t {
        image = images.jipjang_engine,
        quad_x = 18*1, quad_y = 18*1
    }
    t {
        image = images.jipjang_engine,
        quad_x = 18*2, quad_y = 18*1
    }
    t {
        image = images.jipjang_engine,
        quad_x = 18*3, quad_y = 18*1
    }
    --#endregion
    t { -- CENTER
        image = images.jipjang_engine,
        quad_x = 18*0, quad_y = 18*1
    }
    t { -- CONNECT L
        image = images.jipjang_engine,
        quad_x = 18*2, quad_y = 18*2
    }
    t { -- CONNECT R
        image = images.jipjang_engine,
        quad_x = 18*3, quad_y = 18*2
    }
    --#region BACKDROPS
    t {
        image = images.jipjang_engine,
        quad_x = 18*6, quad_y = 18*3,
        layer = 1
    }
    t {
        image = images.jipjang_engine,
        quad_x = 18*4, quad_y = 18*5,
        layer = 1
    }
    t {
        image = images.jipjang_engine,
        quad_x = 18*5, quad_y = 18*5,
        layer = 1
    }
    t {
        image = images.jipjang_engine,
        quad_x = 18*6, quad_y = 18*5,
        layer = 1
    }
    t {
        image = images.jipjang_engine,
        quad_x = 18*7, quad_y = 18*5,
        layer = 1
    }
    --#endregion
    --#region SLABS
    t {
        image = images.jipjang_engine,
        quad_x = 18*4, quad_y = 18*1,
        shape = "slab"
    }
    t {
        image = images.jipjang_engine,
        quad_x = 18*5, quad_y = 18*1,
        shape = "slab_top"
    }
    t {
        image = images.jipjang_engine,
        quad_x = 18*6, quad_y = 18*2,
        shape = "vslab_r"
    }
    t {
        image = images.jipjang_engine,
        quad_x = 18*6, quad_y = 18*1,
        shape = "vslab_r"
    }
    t {
        image = images.jipjang_engine,
        quad_x = 18*7, quad_y = 18*2,
        shape = "vslab_l"
    }
    t {
        image = images.jipjang_engine,
        quad_x = 18*7, quad_y = 18*1,
        shape = "vslab_l"
    }
    --#endregion
    --#region STAIRS
    t {
        image = images.jipjang_engine,
        quad_x = 18*4, quad_y = 18*2,
        shape = "stairs_r"
    }
    t {
        image = images.jipjang_engine,
        quad_x = 18*4, quad_y = 18*3,
        shape = "stairs_r"
    }
    t {
        image = images.jipjang_engine,
        quad_x = 18*5, quad_y = 18*2,
        shape = "stairs_l"
    }
    t {
        image = images.jipjang_engine,
        quad_x = 18*5, quad_y = 18*3,
        shape = "stairs_l"
    }
    t {
        image = images.jipjang_engine,
        quad_x = 18*4, quad_y = 18*4,
        shape = "ud_stairs_r"
    }
    t {
        image = images.jipjang_engine,
        quad_x = 18*5, quad_y = 18*4,
        shape = "ud_stairs_l"
    }
    --#endregion
    --#region STEEP SLOPES
    t {
        image = images.jipjang_engine,
        quad_x = 18*0, quad_y = 18*2,
        shape = "slope_r"
    }
    t {
        image = images.jipjang_engine,
        quad_x = 18*1, quad_y = 18*2,
        shape = "slope_l"
    }
    t {
        image = images.jipjang_engine,
        quad_x = 18*0, quad_y = 18*3,
        shape = "ud_slope_r"
    }
    t {
        image = images.jipjang_engine,
        quad_x = 18*1, quad_y = 18*3,
        shape = "ud_slope_l"
    }
    --#endregion
    --#region GENTLE SLOPES
    t {
        image = images.jipjang_engine,
        quad_x = 18*0, quad_y = 18*4,
        shape = "gentleslope_bottom_r"
    }
    t {
        image = images.jipjang_engine,
        quad_x = 18*1, quad_y = 18*4,
        shape = "gentleslope_top_r"
    }
    t {
        image = images.jipjang_engine,
        quad_x = 18*3, quad_y = 18*4,
        shape = "gentleslope_bottom_l"
    }
    t {
        image = images.jipjang_engine,
        quad_x = 18*2, quad_y = 18*4,
        shape = "gentleslope_top_l"
    }
    t {
        image = images.jipjang_engine,
        quad_x = 18*0, quad_y = 18*5,
        shape = "ud_gentleslope_bottom_r"
    }
    t {
        image = images.jipjang_engine,
        quad_x = 18*1, quad_y = 18*5,
        shape = "ud_gentleslope_top_r"
    }
    t {
        image = images.jipjang_engine,
        quad_x = 18*3, quad_y = 18*5,
        shape = "ud_gentleslope_bottom_l"
    }
    t {
        image = images.jipjang_engine,
        quad_x = 18*2, quad_y = 18*5,
        shape = "ud_gentleslope_top_l"
    }
    --#endregion
    --#endregion
    --#region ENTITIES
    t {
        image = lg.newImage("assets/characters/jipjang_engine/player/small.png"),
        quad_x = 0, quad_y = 0,
        layer = 5, loads_entity = 1
    }
    t {
        image = lg.newImage("assets/entities/enemies/sma4/goomba.png"),
        quad_x = 0, quad_y = 0,
        layer = 5, loads_entity = 2
    }
    --#endregion

    t { -- BRICK BLOCK
        image = images.sma4_bricks,
        animated = {
            speed = 0.03,
            lg.newQuad(0, 0, 16, 16, images.sma4_bricks),
            lg.newQuad(0, 0, 16, 16, images.sma4_bricks),
            lg.newQuad(0, 0, 16, 16, images.sma4_bricks),
            lg.newQuad(0, 0, 16, 16, images.sma4_bricks),

            lg.newQuad(18, 0, 16, 16, images.sma4_bricks),
            lg.newQuad(18*2, 0, 16, 16, images.sma4_bricks),
            lg.newQuad(18*3, 0, 16, 16, images.sma4_bricks)
        },
        hitable = true
    }
end