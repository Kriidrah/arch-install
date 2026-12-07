-----------------
---- GENERAL ----
-----------------

hl.config({
    general = {
        allow_tearing   = false,
        border_size     = 2,
        gaps_in         = 5,
        gaps_out        = 20,
        gaps_workspaces = 0,
        layout          = "dwindle",

        col = {
            active_border   = { colors = {"rgba(33ccffee)", "rgba(00ff99ee)"}, angle = 45 },
            inactive_border = "rgba(595959aa)",
        },
    },

    dwindle = {
        preserve_split = true,
        smart_split    = false,
        smart_resizing = true,
    },

    scrolling = {
        fullscreen_on_one_column = true,
        column_width             = 0.5,
        focus_fit_method         = 1,
        follow_focus             = 1,
        follow_min_visible       = 0.0,
        explicit_column_widths   = "0.35, 0.5, 0.65, 1.0",
    },
})