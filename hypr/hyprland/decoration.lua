--------------------
---- DECORATION ----
--------------------

hl.config({
    decoration = {
        active_opacity   = 1.0,
        inactive_opacity = 1.0,
        rounding       = 15,
        rounding_power = 2,

        blur = {
            enabled   = true,
            ignore_opacity    = true,
            input_methods     = true,
            new_optimizations = true,
            passes    = 2,
            popups    = true,
            size      = 8,
            special   = false,
            vibrancy  = 0.1696,
            xray      = false,
        },

        shadow = {
            enabled      = true,
            color        = 0xee1a1a1a,
            range        = 15,
            render_power = 4,

        },
    },
})