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
