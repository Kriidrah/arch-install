---------------
---- INPUT ----
---------------

hl.config({
    input = {
        focus_on_close = 1,
        follow_mouse   = 1,
        kb_layout      = "fr",
        kb_model       = "pc105",
        kb_options     = "",
        kb_rules       = "",
        kb_variant     = "latin9",
        repeat_delay   = 250,
        repeat_rate    = 35,
        sensitivity    = 0,

        touchpad = {
            disable_while_typing = true,
            natural_scroll       = true,
            scroll_factor        = 0.3,
        },
    },
})

hl.config({
    binds = {
        scroll_event_delay = 0,
    },

    cursor = {
        hotspot_padding  = 1,
        inactive_timeout = 15,
    },
})