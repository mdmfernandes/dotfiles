-- Personal bindings, using the `o` helpers from Omarchy's Hyprland config (Omarchy only).
-- Add new bindings with o.bind or replace defaults with o.rebind.

-- See current bindings and descriptions:
--   omarchy menu keybindings --print

-- Browser on SUPER+B, private window on SUPER+SHIFT+B
-- (Omarchy's SUPER+SHIFT+B was: Browser).
o.bind("SUPER + B", "Browser", { omarchy = "browser" })
o.rebind("SUPER + SHIFT + B", "Browser (private)", { omarchy = "browser --private" })
hl.unbind("SUPER + SHIFT + ALT + B") -- now on SUPER+SHIFT+B

-- Floating terminal on SUPER+SHIFT+RETURN, for quick one-off commands
-- (Omarchy's SUPER+SHIFT+RETURN was: Browser, now on SUPER+B).
o.rebind("SUPER + SHIFT + RETURN", "Terminal (floating)", "omarchy-launch-tui --app-id=org.omarchy.terminal zsh")

-- Browser in the scratchpad on SUPER+ALT+B: show the scratchpad, then open a
-- browser window there (new windows land on the focused workspace). It is Zen's
-- "scratch" profile (create it once: zen-browser --CreateProfile scratch), so dev
-- searches stay out of the main profile; --name sets its window class.
o.bind("SUPER + ALT + B", "Browser in scratchpad", function()
    local ws = hl.get_workspace("special:scratchpad")
    if not (ws and ws.visible) then
        hl.dispatch(hl.dsp.workspace.toggle_special("scratchpad"))
    end
    hl.exec_cmd("uwsm-app -- zen-browser -P scratch --name zen-scratch")
end)

-- Easier-to-reach copies of Omarchy bindings, kept alongside the originals:
-- SUPER+CTRL+TAB needs a Ctrl key many keyboards only have on the left.
o.bind("SUPER + PERIOD", "Former workspace", hl.dsp.focus({ workspace = "previous_per_monitor" }))
o.bind("SUPER + Z", "Full screen", hl.dsp.window.fullscreen({ mode = "fullscreen" }))
