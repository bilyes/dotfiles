-- Personal keybinding overrides for Omarchy.

o.rebind("SUPER + SPACE", "Toggle dictation", "omarchy dictation toggle")
o.rebind("ALT + SPACE", "Omarchy menu", "omarchy-menu toggle root")

-- Window navigation (vim-style), carried over from the native Hypr config.
o.bind("SUPER + H", "Focus left", hl.dsp.focus({ direction = "left" }))
o.rebind("SUPER + L", "Focus right", hl.dsp.focus({ direction = "right" }))
o.rebind("SUPER + J", "Focus down", hl.dsp.focus({ direction = "down" }))
o.rebind("SUPER + K", "Focus up", hl.dsp.focus({ direction = "up" }))

-- Preserve Omarchy actions displaced by the rebinds above.
o.bind("SUPER + SHIFT + J", "Toggle window split", hl.dsp.layout("togglesplit"))
o.bind("SUPER + SHIFT + L", "Cycle workspace layout", "omarchy-hyprland-workspace-layout-toggle")
o.bind("SUPER + SHIFT + K", "Keybindings", "omarchy-menu-keybindings")

for workspace = 1, 10 do
    local key = tostring(workspace % 10)

    o.rebind(
        "CTRL + " .. key,
        "Switch to workspace " .. workspace,
        hl.dsp.focus({ workspace = tostring(workspace) })
    )

    o.rebind(
        "CTRL + SHIFT + " .. key,
        "Move window to workspace " .. workspace,
        hl.dsp.window.move({ workspace = tostring(workspace) })
    )
end

-- Firefox (carried over from native config).
o.bind("SUPER + B", "Firefox", { launch = "firefox" })

-- Toggle floating + center (carried over).
o.rebind("SUPER + SHIFT + SPACE", "Toggle floating", hl.dsp.window.float({ action = "toggle" }))
o.bind("SUPER + SHIFT + SPACE", "Center window", hl.dsp.window.center())

-- Scratchpad (native uses special:magic).
o.bind("SUPER + BACKSLASH", "Scratchpad", hl.dsp.workspace.toggle_special("magic"))
o.bind("SUPER + SHIFT + BACKSLASH", "Move window to scratchpad", hl.dsp.window.move({ workspace = "special:magic" }))

-- Zoom (cursor zoom_factor).
local function zoom(factor)
  return function()
    local current = factor and hl.get_config("cursor.zoom_factor") * factor or 1
    hl.config({ cursor = { zoom_factor = math.max(1, math.min(10, current)) } })
  end
end
o.bind("SUPER + SHIFT + equal", "Zoom in", zoom(1.2), { repeating = true })
o.bind("SUPER + SHIFT + minus", "Zoom out", zoom(0.8), { repeating = true })
o.bind("SUPER + SHIFT + 0", "Reset zoom", zoom())
