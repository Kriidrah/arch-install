-------------------
---- AUTOSTART ----
-------------------

local vars = require("../variables")

hl.on("hyprland.start", function()
    hl.exec_cmd("hyprctl setcursor HYPRCURSOR_THEME HYPRCURSOR_SIZE")
    hl.exec_cmd(vars.terminal)
    hl.exec_cmd("nm-applet")
    hl.exec_cmd("waybar")
    hl.exec_cmd("swaybg -i ~/.config/hypr/wallpaper.jpg -m fit")
end)
