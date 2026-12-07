-----------------
---- CONFIGS ----
-----------------

local vars = require("variables")

require("./hyprland/*")

------------------
---- MONITORS ----
------------------

hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = "auto",
})
