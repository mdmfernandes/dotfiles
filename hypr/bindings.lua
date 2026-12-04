-- Personal bindings, using the `o` helpers from Omarchy's Hyprland config (Omarchy only).
-- Add new bindings with o.bind or replace defaults with o.rebind.

-- See current bindings and descriptions:
--   omarchy menu keybindings --print

-- Cmd+Tab (SUPER+TAB): switch workspaces in most-recently-used order, like
-- macOS app switching. Tap once to jump back to the previous workspace; hold
-- Cmd and keep pressing Tab to go further back. Cmd+Shift+Tab goes the other
-- way. Releasing Cmd (or pausing ~1s) ends the cycle.
-- Replaces Omarchy's SUPER+TAB / SUPER+SHIFT+TAB (see the rebinds below).
local ws_mru = { history = {}, cycle = nil, index = 1, gen = 0 }
local ws_file = (os.getenv("XDG_RUNTIME_DIR") or "/tmp") .. "/hypr-ws-mru"

local function ws_save()
    local f = io.open(ws_file, "w")
    if f then
        f:write(table.concat(ws_mru.history, ","))
        f:close()
    end
end

local function ws_load()
    local f = io.open(ws_file, "r")
    if not f then
        return
    end
    local data = f:read("*a") or ""
    f:close()
    for id in data:gmatch("%-?%d+") do
        table.insert(ws_mru.history, tonumber(id))
    end
end

local function ws_touch(id)
    -- Skip special workspaces
    if not id or id < 1 then
        return
    end
    for i, v in ipairs(ws_mru.history) do
        if v == id then
            table.remove(ws_mru.history, i)
            break
        end
    end
    table.insert(ws_mru.history, 1, id)
    ws_save()
end

local function ws_exists(id)
    for _, ws in ipairs(hl.get_workspaces() or {}) do
        if ws.id == id then
            return true
        end
    end
    return false
end

local function ws_commit()
    if ws_mru.cycle then
        ws_mru.cycle = nil
        local active = hl.get_active_workspace()
        if active then
            ws_touch(active.id)
        end
    end
end

ws_load()
do
    local active = hl.get_active_workspace()
    if active then
        ws_touch(active.id)
    end
end

hl.on("workspace.active", function(ws)
    if not ws then
        return
    end
    if ws_mru.cycle then
        -- Switched by something other than this cycle: end the cycle.
        if ws.id ~= ws_mru.cycle[ws_mru.index] then
            ws_mru.cycle = nil
            ws_touch(ws.id)
        end
    else
        ws_touch(ws.id)
    end
end)

local function ws_step(dir)
    if not ws_mru.cycle then
        local active = hl.get_active_workspace()
        if active then
            ws_touch(active.id)
        end
        local list = {}
        for _, id in ipairs(ws_mru.history) do
            if ws_exists(id) then
                table.insert(list, id)
            end
        end
        if #list < 2 then
            return
        end
        ws_mru.cycle, ws_mru.index = list, 1
    end
    local n = #ws_mru.cycle
    ws_mru.index = ((ws_mru.index - 1 + dir) % n) + 1
    hl.dispatch(hl.dsp.focus({ workspace = tostring(ws_mru.cycle[ws_mru.index]) }))

    -- Fallback in case the Cmd release isn't seen: end the cycle after 1s idle.
    ws_mru.gen = ws_mru.gen + 1
    local gen = ws_mru.gen
    hl.timer(function()
        if ws_mru.gen == gen then
            ws_commit()
        end
    end, { timeout = 1000, type = "oneshot" })
end

-- Was: "Next workspace", hl.dsp.focus({ workspace = "m+1" })
o.rebind("SUPER + TAB", "Recent workspace", function()
    ws_step(1)
end)
-- Was: "Previous workspace", hl.dsp.focus({ workspace = "m-1" })
o.rebind("SUPER + SHIFT + TAB", "Recent workspace (reverse)", function()
    ws_step(-1)
end)
hl.bind("SUPER + SUPER_L", ws_commit, { release = true, transparent = true, non_consuming = true, ignore_mods = true })
hl.bind("SUPER + SUPER_R", ws_commit, { release = true, transparent = true, non_consuming = true, ignore_mods = true })

-- Browser on SUPER+B, private window on SUPER+SHIFT+B
-- (Omarchy's SUPER+SHIFT+B was: Browser).
o.bind("SUPER + B", "Browser", { omarchy = "browser" })
o.rebind("SUPER + SHIFT + B", "Browser (private)", { omarchy = "browser --private" })
hl.unbind("SUPER + SHIFT + ALT + B") -- now on SUPER+SHIFT+B

-- Floating terminal on SUPER+SHIFT+RETURN, for quick one-off commands
-- (Omarchy's SUPER+SHIFT+RETURN was: Browser, now on SUPER+B).
o.rebind("SUPER + SHIFT + RETURN", "Terminal (floating)", "omarchy-launch-tui --app-id=org.omarchy.terminal zsh")
