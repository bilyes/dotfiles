-- Personal keybinding overrides for Omarchy.

o.rebind("SUPER + SPACE", "Toggle dictation", "omarchy dictation toggle")
o.rebind("ALT + SPACE", "Omarchy menu", "omarchy-menu toggle root")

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
