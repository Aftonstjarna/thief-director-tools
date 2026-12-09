if mcm_registry and mcm_registry.register then
    mcm_registry.register({
        id = "director_tools",
        title = "Director Tools",
        subtitle = "Godmode, AI disable, noclip/fly, and superspeed for video capture",
        items = {
            { type = "header", label = "Cheats & Toggles (cam_user.cfg)" },
            {
                type = "bool",
                var = "dt_godmode",
                label = "Godmode",
                default = 0,
                desc = "Restore player HP automatically so you cannot die during captures."
            },
            {
                type = "bool",
                var = "dt_ai_disable",
                label = "AI Disable (Ignore Player)",
                default = 0,
                desc = "Keep AIs unaware of the player and clear active awareness."
            },
            {
                type = "bool",
                var = "dt_speed_enabled",
                label = "Superspeed",
                default = 0,
                desc = "Apply the configured movement speed multiplier."
            },
            {
                type = "int",
                var = "dt_speed_mult",
                label = "Superspeed Multiplier",
                default = 200,
                min = 100,
                max = 500,
                step = 25,
                suffix = "%",
                desc = "Movement speed percentage when Superspeed is enabled."
            },
            {
                type = "bool",
                var = "dt_notify",
                label = "HUD Toggle Notices",
                default = 1,
                desc = "Show brief [Director] messages when toggling tools via hotkeys."
            },

            { type = "header", label = "Hotkeys (user.bnd)" },
            {
                type = "bind",
                filter = "kbm",
                label = "Toggle Godmode",
                command = "set dt_toggle_god 1",
                desc = "Toggle Godmode mid-mission."
            },
            {
                type = "bind",
                filter = "kbm",
                label = "Toggle AI Disable",
                command = "set dt_toggle_ai 1",
                desc = "Toggle AI ignore/disable mid-mission."
            },
            {
                type = "bind",
                filter = "kbm",
                label = "Sleep All AI",
                command = "set dt_toggle_sleep 1",
                desc = "Trigger Dark Engine ai_sleep_all command."
            },
            {
                type = "bind",
                filter = "kbm",
                label = "Toggle Noclip",
                command = "set dt_toggle_noclip 1",
                desc = "Toggle Dark Engine noclip mode."
            },
            {
                type = "bind",
                filter = "kbm",
                label = "Toggle Fly",
                command = "set dt_toggle_fly 1",
                desc = "Toggle Dark Engine fly mode."
            },
            {
                type = "bind",
                filter = "kbm",
                label = "Toggle Superspeed",
                command = "set dt_toggle_speed 1",
                desc = "Toggle Superspeed multiplier mid-mission."
            }
        }
    })
end
