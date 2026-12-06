-- Personal input overrides for Omarchy.

-- Apple internal keyboard:
-- left Option <-> left Command; right Option -> right Control.
-- Hyprland 0.57 resolves keybind modifiers against the GLOBAL keymap, so the
-- remap must live in `input.kb_options` to affect binds. Detection against DMI
-- keeps shared dotfiles from swapping keys on non-Mac machines (input device
-- names vary by generation: "Apple Internal Keyboard" vs "Apple SPI Keyboard").
local is_macbook = false
do
    local f = io.open("/sys/class/dmi/id/product_name", "r")
    if f then
        local name = f:read("*l")
        f:close()
        if name and name:find("MacBook", 1, true) then
            is_macbook = true
        end
    end
end

if is_macbook then
    local existing = hl.get_config("input.kb_options")
    local remap = "altwin:swap_lalt_lwin,ctrl:ralt_rctrl"
    hl.config({
        input = {
            kb_options = (existing and existing ~= "") and (existing .. "," .. remap) or remap,
        },
    })
end
