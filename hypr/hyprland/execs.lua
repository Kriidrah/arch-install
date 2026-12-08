-------------------
---- AUTOSTART ----
-------------------

local vars = require("../variables")

hl.on("hyprland.start", function()
    hl.exec_cmd("regreet; hyprctl dispatch 'hl.dsp.exit()'")
    --hl.exec_cmd(vars.terminal)
    --hl.exec_cmd("nm-applet")
    --hl.exec_cmd("waybar --config /etc/hyprlogin/waybar.conf")
    --hl.exec_cmd("hyprpaper --config /etc/hyprlogin/hyprpaper.conf")
end)
