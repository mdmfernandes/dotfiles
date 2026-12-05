-- Input overrides for Hyprland (on Omarchy, these replace its defaults).
-- Generic laptop touchpad. On a Mac, link input.mac.lua as ~/.config/hypr/input.lua instead.
-- See Omarchy's defaults for other options: /usr/share/omarchy/default/hypr/input.lua

-- Keyboard layout and options.
-- See https://wiki.hypr.land/Configuring/Basics/Variables/#input
hl.config({
    input = {
        -- Use multiple keyboard layouts and switch between them with Left Alt + Right Alt (Right Alt stays AltGr).
        kb_layout = "pt,us",
        kb_options = "compose:caps,grp:alt_altgr_toggle",

        -- Change speed of keyboard repeat.
        repeat_rate = 40,
        repeat_delay = 250,

        -- Increase sensitivity for mouse/trackpad (default: 0).
        sensitivity = 0.35,

        -- Turn off mouse acceleration (default: adaptive).
        accel_profile = "flat",

        touchpad = {
            -- Use natural (inverse) scrolling.
            natural_scroll = true,

            -- Use two-finger clicks for right-click instead of lower-right corner.
            clickfinger_behavior = true,

            -- Control the speed of your scrolling.
            scroll_factor = 0.3,

            -- Disable the touchpad while typing.
            disable_while_typing = true,
        },
    },
})

-- Enable touchpad gestures for changing workspaces.
-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Gestures/
hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })
