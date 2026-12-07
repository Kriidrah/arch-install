---------------------
---- KEYBINDINGS ----
---------------------

local vars = require("../variables")

hl.bind("SUPER + " .. " + M", hl.dsp.exec_cmd("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'"))
hl.bind("SUPER + " .. " + B", hl.dsp.window.pseudo())
hl.bind("SUPER + " .. " + J", hl.dsp.layout("togglesplit"))    -- dwindle only

local function multiple_binds(keybinds, action, flags)
    for _, keybind in ipairs(keybinds) do
        hl.bind(keybind, action, flags)
    end
end
end

for i = 1, 10 do
    local key = i % 10 -- 10 maps to key 0
    hl.bind(vars.kbGoToWs .. " + " .. key,              hl.dsp.focus({ workspace = i }))
    hl.bind(vars.kbMoveWinToWs .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

-- Go to workspace -1/+1
multiple_binds(vars.kbPrevWs, hl.dsp.focus({ workspace = "-1" }), repeating_unless_mouse)
multiple_binds(vars.kbNextWs, hl.dsp.focus({ workspace = "+1" }), repeating_unless_mouse)

-- Move window to workspace -1/+1
multiple_binds(vars.kbMoveWinToWsNext, hl.dsp.window.move({ workspace = "+1" }), repeating_unless_mouse)
multiple_binds(vars.kbMoveWinToWsPrev, hl.dsp.window.move({ workspace = "-1" }), repeating_unless_mouse)

-- Window groups
hl.bind(vars.kbWindowCycleNext,      hl.dsp.window.cycle_next(), repeating)
hl.bind(vars.kbWindowCyclePrev,      hl.dsp.window.cycle_next({ next = false }), repeating)
hl.bind(vars.kbWindowGroupCycleNext, hl.dsp.group.next(), repeating)
hl.bind(vars.kbWindowGroupCyclePrev, hl.dsp.group.prev(), repeating)
hl.bind(vars.kbToggleGroup,          hl.dsp.group.toggle())
hl.bind(vars.kbUngroup,              hl.dsp.window.move({ out_of_group = true }))
hl.bind(vars.kbGroupLockActive,      hl.dsp.group.lock())

-- Window actions
for _, dir in ipairs({ "left", "right", "up", "down" }) do
    hl.bind("SUPER + " .. dir,         hl.dsp.focus({ direction = dir }))
    hl.bind("SUPER + SHIFT + " .. dir, hl.dsp.window.move({ direction = dir }))
end

hl.bind(vars.kbWindowDecreaseWidth,  fn.resize_active_window(-10, 0), repeating)
hl.bind(vars.kbWindowIncreaseWidth,  fn.resize_active_window(10, 0), repeating)
hl.bind(vars.kbWindowDecreaseHeight, fn.resize_active_window(0, -10), repeating)
hl.bind(vars.kbWindowIncreaseHeight, fn.resize_active_window(0, 10), repeating)

hl.bind({ vars.kbMoveWindow, "SUPER + mouse:272" },   hl.dsp.window.drag(), mouse)
hl.bind({ vars.kbResizeWindow, "SUPER + mouse:273" }, hl.dsp.window.resize(), mouse)
hl.bind(vars.kbCenterWindow,                          hl.dsp.window.center())
hl.bind(vars.kbNormalizeWindow,                       function() hl.dispatch(hl.dsp.window.resize(fn.resize_by_screen(55, 70))) hl.dispatch(hl.dsp.window.center()) end)

hl.bind(vars.kbWindowPip, function()
    local a = hl.get_active_window()
    if a then
        local pip = fn.move_actions(a) or {}
        if not a.floating then table.insert(pip, 1, hl.dsp.window.float()) end
        table.insert(pip, hl.dsp.window.pin({ action = "on", window = "address:" .. a.address }))

        for _, x in ipairs(pip) do
            hl.dispatch(x)
        end
    end
end)

hl.bind(vars.kbPinWindow,                hl.dsp.window.pin())
hl.bind(vars.kbWindowFullscreen,         hl.dsp.window.fullscreen({ mode = "fullscreen" }))
hl.bind(vars.kbWindowBorderedFullscreen, hl.dsp.window.fullscreen({ mode = "maximized" }))
hl.bind(vars.kbToggleWindowFloating,     hl.dsp.window.float())
hl.bind(vars.kbCloseWindow,              hl.dsp.window.close())

-- Apps
hl.bind(vars.kbTerminal,    hl.dsp.exec_cmd(vars.terminal))
hl.bind(vars.kbFileManager, hl.dsp.exec_cmd(vars.fileManager))
hl.bind(vars.kbLauncher,    hl.dsp.exec_cmd(vars.launcher))
hl.bind(vars.kbBrowser,     hl.dsp.exec_cmd(vars.browser))
hl.bind(vars.kbEditor,      hl.dsp.exec_cmd(vars.editor))

-- Utilities
hl.bind(vars.kbClipboard,            hl.dsp.exec_cmd(vars.clipboard))
hl.bind(vars.kbClipboardPasteLatest, hl.dsp.exec_cmd(vars.clipboard), locked)
hl.bind(vars.kbScreenshot,           hl.dsp.exec_cmd(vars.screenshot), locked)
hl.bind(vars.kbScreenshotFreeze,     hl.dsp.global(vars.screenshot))
hl.bind(vars.kbScreenshotRegion,     hl.dsp.global(vars.screenshot))

-- Brightness
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"), { locked = true, repeating = true })

-- Media
hl.bind({ vars.kbMediaToggle, "XF86AudioPlay", "XF86AudioPause" }, hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind({ vars.kbMediaNext, "XF86AudioNext" },                     hl.dsp.exec_cmd("playerctl next"),       { locked = true })
hl.bind({ vars.kbMediaPrev, "XF86AudioPrev" },                     hl.dsp.exec_cmd("playerctl previous"),   { locked = true })
hl.bind({ vars.kbMediaStop, "XF86AudioStop" },                     hl.dsp.exec_cmd("playerctl stop"),       { locked = true })

-- Volume
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ 0; wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ 0; wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      { locked = true, repeating = true })
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),                                            { locked = true, repeating = true })
hl.bind("XF86AudioMicMute",     hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),                                          { locked = true, repeating = true })

-- Misc
hl.bind(vars.kbLock,  hl.dsp.exec_cmd("hyprlock -c /etc/hyprlogin/hyprlock.conf"))
hl.bind(vars.kbSleep, hl.dsp.exec_cmd("systemctl suspend"), locked)
