-- Personal look'n'feel and window rule overrides for Omarchy.
--
-- Conditional modal/dialog float rules use hl.window_rule directly rather than o.window:
-- o.window(..., { float = true }) records match.class in o.floating_apps.class, which would
-- cause Omarchy's floating workspace mode to treat every Firefox/Thunderbird window as self-floating.

hl.config({
    general = {
        gaps_in = 1,
        gaps_out = 2,
        border_size = 1,
    },
})

-- Firefox About window - always float centered, not tiled
hl.window_rule({
    name = "Firefox About",
    match = { class = "^(firefox|FirefoxPrivate)$", title = "^(About Mozilla Firefox)$" },
    float = true,
    center = true,
})

-- Thunderbird login / OAuth popups - float centered on current workspace
hl.window_rule({
    name = "Thunderbird Login Modal",
    match = { class = "org.mozilla.Thunderbird", modal = true },
    float = true,
    center = true,
})

hl.window_rule({
    name = "Thunderbird Login Float",
    match = { class = "org.mozilla.Thunderbird", float = true },
    center = true,
})

hl.window_rule({
    name = "Thunderbird OAuth Title",
    match = {
        class = "org.mozilla.Thunderbird",
        title = "^(Authentication Required.*|Sign in.*|Log in.*|.*OAuth.*|.*Google.*|.*Microsoft.*)$",
    },
    float = true,
    center = true,
})

-- App workspace assignments. Hyprland window rules can only name a global
-- workspace id, so instead of `workspace = "N"` these tag the windows and the
-- hook below resolves N against the monitor the window actually opens on.
o.window({ class = "org.mozilla.Thunderbird", float = false, modal = false }, {
    tag = "+appslot4",
    no_initial_focus = true,
    focus_on_activate = false,
})
o.window({ class = "signal", title = "Signal" }, {
    tag = "+appslot4",
    no_initial_focus = true,
    focus_on_activate = false,
})
o.window({ class = "heroic", title = "^(Heroic Games Launcher)$" }, {
    tag = "+appslot5",
    no_initial_focus = true,
    focus_on_activate = false,
})
-- Older Steam clients use the class "Steam"
o.window("^([Ss]team)$", {
    tag = "+appslot5",
    no_initial_focus = true,
    focus_on_activate = false,
})
o.window({ class = "FirefoxPrivate", title = "(.*)(Mozilla Firefox)$", float = false, modal = false }, {
    tag = "+appslot3",
    no_initial_focus = true,
    focus_on_activate = false,
})
o.window({ class = "^(Tor Browser)", title = "(.*)(Tor Browser)$" }, {
    tag = "+appslot6",
    no_initial_focus = true,
    focus_on_activate = false,
})

-- eDP-1 owns global ids 1-10 and HDMI-A-1 owns 11-20, so a static
-- `workspace = "4"` would create a guest workspace on the other monitor.
hl.on("window.open", function(window)
    if not window or not window.address then return end

    local slot
    for _, tag in ipairs(window.tags or {}) do
        local n = tag:match("^appslot(%d+)%*?$") -- rule tags may carry a trailing "*"
        if n then slot = tonumber(n) break end
    end
    if not slot then return end

    local monitor = window.monitor or hl.get_active_monitor()
    if not monitor then return end

    local address = "address:" .. window.address
    hl.timer(function()
        hl.dispatch(hl.dsp.window.move({
            window = address,
            workspace = tostring(o.workspaces.workspace_id(monitor, slot)),
            follow = false,
        }))
    end, { type = "oneshot", timeout = 1 })
end)

o.window("^(qalculate-gtk)$", { float = true })

-- Picture-in-Picture: stay on the workspace where it was created.
-- Anonymous rules evaluate after named ones, and Omarchy's pip rules are
-- anonymous and load earlier, so these later anonymous rules override
-- their pin = true.
hl.window_rule({
    match = { tag = "pip" },
    float = true,
    pin = false,
    keep_aspect_ratio = false,
})

-- Google Meet PiP uses a meeting title instead of "Picture-in-Picture".
hl.window_rule({
    match = { title = "^Meet - .+" },
    float = true,
    pin = false,
    keep_aspect_ratio = false,
})
