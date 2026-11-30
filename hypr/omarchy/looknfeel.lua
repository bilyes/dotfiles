hl.config({
  general = {
    gaps_in = 2,
    gaps_out = 4,

    border_size = 1,
  },
})

-- Personal window rules for Omarchy (carried over from native config).

o.window({ class = "^(firefox|FirefoxPrivate)$", title = "^(About Mozilla Firefox)$" }, { name = "Firefox About", float = true, center = true })

o.window({ class = "org.mozilla.Thunderbird", modal = true }, { name = "Thunderbird Login Modal", float = true, center = true })
o.window({ class = "org.mozilla.Thunderbird", float = true }, { name = "Thunderbird Login Float", center = true })
o.window({ class = "org.mozilla.Thunderbird", title = "^(Authentication Required.*|Sign in.*|Log in.*|.*OAuth.*|.*Google.*|.*Microsoft.*)$" }, { name = "Thunderbird OAuth Title", float = true, center = true })
o.window({ class = "org.mozilla.Thunderbird", float = false, modal = false }, { workspace = "4", no_initial_focus = true })

o.window({ class = "signal", title = "Signal" }, { workspace = "4", no_initial_focus = true })

o.window({ class = "heroic", title = "^(Heroic Games Launcher)$" }, { workspace = "5", no_initial_focus = true })

o.window({ class = "^([Ss]team)$" }, { workspace = "5", no_initial_focus = true })

o.window({ class = "FirefoxPrivate", title = "(.*)(Mozilla Firefox)$", float = false, modal = false }, { workspace = "3", no_initial_focus = true })

o.window({ class = "^(Tor Browser)", title = "(.*)(Tor Browser)$" }, { workspace = "6", no_initial_focus = true })