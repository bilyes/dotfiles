-- Personal keybinding overrides for Omarchy.

-- Applications
o.bind("SUPER + B", "Browser", { omarchy = "browser" })
o.bind("SUPER + E", "File manager", { omarchy = "files" })

-- Launcher, dictation, lock, capture
o.rebind("SUPER + SPACE", "Toggle dictation", "omarchy dictation toggle")
o.rebind("ALT + SPACE", "Omarchy menu", "omarchy-menu toggle root")
o.bind("XF86HomePage", "Toggle dictation", "omarchy dictation toggle", { locked = true })
o.bind("CTRL + ALT + L", "Lock system", "omarchy-system-lock")
o.rebind("SUPER + P", "Screenshot", "omarchy-capture-screenshot")
o.rebind("SUPER + SHIFT + P", "Extract text (OCR) from screenshot", "omarchy-capture-text")

-- Window navigation (vim-style), carried over from the native Hypr config.
o.bind("SUPER + H", "Focus left", hl.dsp.focus({ direction = "left" }))
o.rebind("SUPER + L", "Focus right", hl.dsp.focus({ direction = "right" }))
o.rebind("SUPER + J", "Focus down", hl.dsp.focus({ direction = "down" }))
o.rebind("SUPER + K", "Focus up", hl.dsp.focus({ direction = "up" }))

-- Preserve Omarchy actions displaced by the rebinds above.
o.bind("SUPER + SHIFT + J", "Toggle window split", hl.dsp.layout("togglesplit"))
o.bind("SUPER + SHIFT + L", "Cycle workspace layout", "omarchy-hyprland-workspace-layout-toggle")
o.bind("SUPER + SHIFT + K", "Keybindings", "omarchy-menu-keybindings")

-- Toggle floating and center in one press (two binds run top-to-bottom; nil description
-- keeps the centering half out of the keybindings menu).
o.rebind("SUPER + T", "Toggle window floating/tiling", hl.dsp.window.float({ action = "toggle" }))
o.bind("SUPER + T", nil, hl.dsp.window.center())

-- Workspaces
for workspace = 1, 10 do
    local key = tostring(workspace % 10)

    o.rebind(
        "CTRL + " .. key,
        "Switch to workspace " .. workspace,
        o.workspaces.focus(workspace)
    )

    o.rebind(
        "CTRL + SHIFT + " .. key,
        "Move window to workspace " .. workspace,
        o.workspaces.move_window(workspace)
    )
end

-- Scratchpad (targets Omarchy's special:scratchpad workspace)
o.bind("SUPER + BACKSLASH", "Toggle scratchpad", hl.dsp.workspace.toggle_special("scratchpad"))
o.bind("SUPER + SHIFT + BACKSLASH", "Move window to scratchpad", hl.dsp.window.move({ workspace = "special:scratchpad" }))

-- Smooth multiplicative zoom (replaces Omarchy's +1 zoom and adds zoom out).
local function zoom(factor)
    return function()
        local current = factor and (hl.get_config("cursor.zoom_factor") or 1) * factor or 1
        hl.config({ cursor = { zoom_factor = math.max(1, math.min(10, current)) } }) -- allowed: 1-10
    end
end
o.rebind("SUPER + CTRL + Z", "Zoom in", zoom(1.2), { repeating = true })
o.bind("SUPER + CTRL + SHIFT + Z", "Zoom out", zoom(0.8), { repeating = true })
o.rebind("SUPER + CTRL + ALT + Z", "Reset zoom", zoom())

-- flea --default: begin. Written by `flea --default`; `flea --default off` removes the block whole.
hl.unbind("SUPER + SHIFT + F")
o.bind("SUPER + SHIFT + F", "File manager", { launch = 'flea --gui' })
hl.unbind("SUPER + ALT + SHIFT + F")
o.bind("SUPER + ALT + SHIFT + F", "File manager (cwd)", { launch = 'flea --gui "$(omarchy-cmd-terminal-cwd)"' })
-- flea --default: end.

-- flea --picker: begin. Written by `flea --picker`; `flea --picker off` removes the block whole.
o.window("com.thisisgm.flea.picker", { tag = "+floating-window" })
-- flea --picker: end.
