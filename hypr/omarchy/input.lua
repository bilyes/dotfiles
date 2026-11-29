-- Personal input overrides for Omarchy.

hl.config({
    input = {
        kb_options = (hl.get_config("input.kb_options") or "") .. ",altwin:swap_alt_win",
    },
})
