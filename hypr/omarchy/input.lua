-- Personal input overrides for Omarchy.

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

hl.config({
    input = {
        kb_options = (hl.get_config("input.kb_options") or "") .. (apple_keyboard and ",altwin:swap_alt_win" or ""),
    },
})