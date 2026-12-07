----------------
----  MISC  ----
----------------

local vars = require("../variables")

hl.config({
    misc = {
        allow_session_lock_restore = true,
        animate_manual_resizes       = false,
        animate_mouse_windowdragging = false,
        background_color             = "rgb(201f23)",
        disable_hyprland_logo        = true,
        focus_on_activate            = true,
        force_default_wallpaper      = 0,
        key_press_enables_dpms       = true,
        middle_click_paste           = false,
        mouse_move_enables_dpms      = true,
        on_focus_under_fullscreen    = 2,
        session_lock_xray            = true,
    },
})

hl.config({
    debug = {
        error_position = 1
    }
})
