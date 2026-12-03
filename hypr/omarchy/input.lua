-- Personal input overrides for Omarchy.

-- Apple internal keyboard:
-- left Option <-> left Command; right Option -> right Control.
-- Hyprland 0.57 resolves keybind modifiers against the GLOBAL keymap, so the
-- remap must live in `input.kb_options` to affect binds. Detection against
-- /proc/bus/input/devices keeps shared dotfiles from swapping keys on machines
-- without this Apple keyboard.
local apple_keyboard = false
do
    local f = io.open("/proc/bus/input/devices", "r")
    if f then
        local contents = f:read("*a")
        f:close()
        if contents and contents:find("Apple Internal Keyboard", 1, true) then
            apple_keyboard = true
        end
    end
end

if apple_keyboard then
    local existing = hl.get_config("input.kb_options")
    local remap = "altwin:swap_lalt_lwin,ctrl:ralt_rctrl"
    hl.config({
        input = {
            kb_options = (existing and existing ~= "") and (existing .. "," .. remap) or remap,
        },
    })
end
