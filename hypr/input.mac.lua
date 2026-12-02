-- Input overrides for Hyprland. Replaces Omarchy's defaults.
-- Mac-specific (Apple keyboard, MacBook trackpad): symlink as ~/.config/hypr/input.lua only on a Mac.

-- Keyboard layout and options.
-- See https://wiki.hypr.land/Configuring/Basics/Variables/#input
hl.config({
    input = {
        -- Use multiple keyboard layouts and switch between them with Left Alt + Right Alt (Right Alt stays AltGr).
        kb_layout = "pt,us",
        kb_options = "caps:escape,grp:alt_altgr_toggle",

        -- Use a specific keyboard variant if needed (e.g. intl for international keyboards).
        kb_variant = "mac",
        kb_model = "apple",

        -- Change speed of keyboard repeat.
        repeat_rate = 40,
        repeat_delay = 250,

        -- Start with numlock on by default.
        numlock_by_default = true,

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
            scroll_factor = 0.4,

            -- Disable the touchpad while typing.
            disable_while_typing = true,

            -- Require a physical click; taps don't click.
            tap_to_click = false,
        },
    },
})

-- App-specific touchpad scroll speeds.
-- o.window("(Alacritty|kitty)", { scroll_touchpad = 1.5 })
-- o.window("foot", { scroll_touchpad = 2.0 })
-- o.window("com.mitchellh.ghostty", { scroll_touchpad = 0.2 })

-- Enable touchpad gestures for changing workspaces.
-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Gestures/
hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })
