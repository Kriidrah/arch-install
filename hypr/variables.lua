-------------------
---- VARIABLES ----
-------------------

local scheme = require("scheme")

return {
    ---- HYPRLAND ----

    -- Apps
    terminal    = "foot",
    fileManager = "dolphin",
    launcher    = "hyprlauncher",
    browser     = "zen-browser",
    editor      = "nvim",
    clipboard   = "copyq",
    screenshot  = "flameshot",

    -- Window styling
    activeWindowBorderColour   = "rgba(" .. scheme.primary .. "ff)",
    inactiveWindowBorderColour = "rgba(" .. scheme.onSurfaceVariant .. "ff)",

    -- Misc
    cursorTheme                = "Bibata-Original-Classic",
    cursorSize                 = "24",

    ---- KEYBINDS ----

    -- Modifier only, the actual binds will be mod + 0-9.
    kbGoToWs                   = "SUPER",
    kbMoveWinToWs              = "SUPER + ALT",

    -- Workspaces
    kbMoveWinToWsNext          = { "SUPER + ALT + mouse_down", "SUPER + ALT + Page_Down", "CTRL + SUPER + SHIFT + Right" },
    kbMoveWinToWsPrev          = { "SUPER + ALT + mouse_up", "SUPER + ALT + Page_Up", "CTRL + SUPER + SHIFT + Left" },
    kbNextWs                   = { "SUPER + mouse_down", "CTRL + SUPER + Right", "SUPER + Page_Down" },
    kbPrevWs                   = { "SUPER + mouse_up", "CTRL + SUPER + Left", "SUPER + Page_Up" },

    -- Window Group
    kbWindowCycleNext          = "ALT + TAB",
    kbWindowCyclePrev          = "SHIFT + ALT + TAB",
    kbWindowGroupCycleNext     = "CTRL + ALT + TAB",
    kbWindowGroupCyclePrev     = "CTRL + SHIFT + ALT + TAB",
    kbUngroup                  = "SUPER + U",
    kbToggleGroup              = "SUPER + Comma",
    kbGroupLockActive          = "SUPER + SHIFT + Comma",

    -- Window Actions
    kbWindowDecreaseWidth      = { "SUPER + Minus", "SUPER + ALT + Left" },
    kbWindowIncreaseWidth      = { "SUPER + Equal", "SUPER + ALT + Right" },
    kbWindowDecreaseHeight     = { "SUPER + SHIFT + Minus", "SUPER + ALT + Up" },
    kbWindowIncreaseHeight     = { "SUPER + SHIFT + Equal", "SUPER + ALT + Down" },

    kbMoveWindow               = "SUPER + Z",
    kbResizeWindow             = "SUPER + X",
    kbCenterWindow             = "CTRL + SUPER + Backslash",
    kbNormalizeWindow          = "CTRL + SUPER + ALT + Backslash",
    kbWindowPip                = "SUPER + ALT + Backslash",
    kbPinWindow                = "SUPER + P",
    kbWindowFullscreen         = "SUPER + F",
    kbWindowBorderedFullscreen = "SUPER + ALT + F",
    kbToggleWindowFloating     = "SUPER + ALT + Space",
    kbCloseWindow              = "SUPER + C",

    -- Apps
    kbTerminal                 = "SUPER + Q",
    kbFileManager              = "SUPER + E",
    kbLauncher                 = "SUPER + SUPER_L",
    kbBrowser                  = "SUPER + W",
    kbEditor                   = "SUPER + S",
    kbAudioSettings            = "CTRL + ALT + V",

    -- Utilities
    kbClipboard                = "SUPER + V",
    kbClipboardPasteLatest     = "CTRL + SHIFT + ALT + V",
    kbScreenshot               = "Print",
    kbScreenshotFreeze         = "SUPER + SHIFT + S",
    kbScreenshotRegion         = "SUPER + SHIFT + ALT + S",

    -- Media
    kbMediaToggle              = "CTRL + SUPER + Space",
    kbMediaNext                = "CTRL + SUPER + Equal",
    kbMediaPrev                = "CTRL + SUPER + Minus",
    kbMediaStop                = "CTRL + SUPER + Backspace",

    -- Misc
    kbLock                     = "SUPER + L",
    kbRestoreLock              = "SUPER + ALT + L",
    kbSleep                    = "SUPER + SHIFT + L",
}
