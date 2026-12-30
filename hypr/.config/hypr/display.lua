-- display.lua

local internal = "eDP-1"
local external = "HDMI-A-1"
local res      = "1920x1080@60"
local scale    = "1.25"

-- Logical position: 1920 / 1.25 = 1536
local external_x = "1536x0"

-- Global: keybinds.lua reads and writes these
ws_layouts = {}

local PERSISTENT_MAX = 5  -- workspaces 1-5 are pinned, 6-10 are dynamic
local display_mode   = 1  -- 1 extend, 2 mirror, 3 external only, 4 internal only
local ext_ok        = false -- is the external monitor plugged in? (set on apply)

-- Reads the kernel's DRM status for the external output
local function external_connected()
    local p = io.popen("cat /sys/class/drm/*-" .. external .. "/status 2>/dev/null")
    if not p then return false end
    local out = p:read("*a") or ""
    p:close()
    for line in out:gmatch("[^\n]+") do
        if line:match("^%s*connected%s*$") then return true end
    end
    return false
end

-- Which monitor a workspace belongs on
local function monitor_for(i)
    if not ext_ok or display_mode == 4 then return internal end
    if display_mode == 3 or i > 1 then return external end
    return internal -- workspace 1 always stays on internal when external is connected
end

function apply_workspace_rule(i)
    if i > 10 then return end
    hl.workspace_rule({
        workspace  = tostring(i),
        persistent = i <= PERSISTENT_MAX,
        layout     = ws_layouts[i],
        monitor    = monitor_for(i),
    })
end

local function apply_display_mode(m)
    display_mode = m
    ext_ok = external_connected()

    -- NEW: software cursor only while mirroring (2 = Hyprland's default, auto)
    hl.config({ cursor = { no_hardware_cursors = (ext_ok and m == 2) and 1 or 2 } })

    if not ext_ok or m == 4 then
        hl.monitor({ output = internal, mode = res, position = "0x0", scale = scale, disabled = false, mirror = "" })
        if ext_ok then hl.monitor({ output = external, disabled = true }) end
    elseif m == 3 then
        hl.monitor({ output = internal, disabled = true })
        hl.monitor({ output = external, mode = res, position = "0x0", scale = scale, disabled = false })
    elseif m == 2 then
        hl.monitor({ output = external, mode = res, position = "0x0", scale = scale, disabled = false })
        hl.monitor({ output = internal, mode = res, position = "0x0", scale = scale, disabled = false, mirror = external })
    else -- extend
        hl.monitor({ output = internal, mode = res, position = "0x0",      scale = scale, disabled = false, mirror = "" })
        hl.monitor({ output = external, mode = res, position = external_x, scale = scale, disabled = false })
    end

    for i = 1, 10 do apply_workspace_rule(i) end
end

apply_display_mode(1) -- default at login

-- GNOME-style cycle: Join Displays -> Mirror -> External only -> Internal only
-- GNOME-style cycle: Join Displays -> Mirror -> External only -> Internal only
local NOCTALIA = "noctalia"  -- process name; verify with: pgrep -a noctalia

-- Restart the shell after the monitor layout changes so its bar is drawn on the active screens
local function restart_shell()
    hl.dispatch(hl.dsp.exec_cmd(
        "sh -c 'sleep 1.5; pkill -x " .. NOCTALIA .. "; sleep 0.5; " .. NOCTALIA .. " >/dev/null 2>&1 &'"
    ))
end

local MODE_NAMES = { "Join Displays", "Mirror", "External only", "Internal only" }

local function cycle_display()
    display_mode = display_mode % 4 + 1
    apply_display_mode(display_mode)
    restart_shell()

    local label = MODE_NAMES[display_mode]
    if not ext_ok then label = "Internal only (external not connected)" end
    hl.dispatch(hl.dsp.exec_cmd("notify-send -t 1500 'Display' '" .. label .. "'"))
end

hl.bind("F1", cycle_display)
hl.bind("XF86Display", cycle_display)