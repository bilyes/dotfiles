-- Personal window rule overrides for Omarchy.
-- Loaded from hypr/omarchy/bindings.lua (Omarchy's hyprland.lua does not require hypr.rules).
--
-- Conditional modal/dialog float rules use hl.window_rule directly rather than o.window:
-- o.window(..., { float = true }) records match.class in o.floating_apps.class, which would
-- cause Omarchy's floating workspace mode to treat every Firefox/Thunderbird window as self-floating.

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

-- App workspace assignments
o.window({ class = "org.mozilla.Thunderbird", float = false, modal = false }, {
    workspace = "4",
    no_initial_focus = true,
})
o.window({ class = "signal", title = "Signal" }, {
    workspace = "4",
    no_initial_focus = true,
})
o.window({ class = "heroic", title = "^(Heroic Games Launcher)$" }, {
    workspace = "5",
    no_initial_focus = true,
})
-- Older Steam clients use the class "Steam"
o.window("^([Ss]team)$", {
    workspace = "5",
    no_initial_focus = true,
})
o.window({ class = "FirefoxPrivate", title = "(.*)(Mozilla Firefox)$", float = false, modal = false }, {
    workspace = "3",
    no_initial_focus = true,
})
o.window({ class = "^(Tor Browser)", title = "(.*)(Tor Browser)$" }, {
    workspace = "6",
    no_initial_focus = true,
})

o.window("^(qalculate-gtk)$", { float = true })
