local vars   = require("../variables")
local scheme = require("../scheme")

hl.config({
    group = {
        col = {
            border_active          = vars.activeWindowBorderColour,
            border_inactive        = vars.inactiveWindowBorderColour,
            border_locked_active   = vars.activeWindowBorderColour,
            border_locked_inactive = vars.inactiveWindowBorderColour,
        },
        groupbar = {
            font_size                 = 15,
            gaps_in                   = 3,
            gaps_out                  = 3,
            gradients                 = true,
            gradient_round_only_edges = false,
            gradient_rounding         = 5,
            height                    = 25,
            indicator_height          = 0,
            text_color                = "rgba(" .. scheme.onPrimary .. "ff)",
            col                       = {
                active          = "rgba(" .. scheme.primary .. "ff)",
                inactive        = "rgba(" .. scheme.outline .. "ff)",
                locked_active   = "rgba(" .. scheme.primary .. "ff)",
                locked_inactive = "rgba(" .. scheme.secondary .. "ff)",
            },
        },
    },
})
