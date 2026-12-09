if mcm_registry and mcm_registry.register then
    mcm_registry.register({
        id = "director_tools",
        title = "Director Tools",
        subtitle = "Godmode, AI disable/sleep, noclip, zero gravity, and superspeed for video capture",
        items = {
            { type = "header", label = "Cheats & Toggles (cam_user.cfg)" },
            {
                type = "bool",
                var = "enable_cheats",
                label = "Enable Cheats",
                default = 0,
                desc = "Unlocks Noclip and AI Disable; disables Steam achievements while active.",
                confirm = {
                    title = "Enable Cheats?",
                    message = "Enabling enable_cheats unlocks Noclip and AI Disable, but disables Steam achievements while active.",
                    confirm_label = "Enable",
                    cancel_label = "Cancel",
                    when = "enable"
                }
            },
            {
                type = "bool",
                var = "dt_godmode",
                label = "Godmode",
                default = 0,
                desc = "Set SlayResult to no-effect, raise MAX_HP and HitPoints to 10000, and refill on damage."
            },
            {
                type = "bool",
                var = "dt_ai_disable",
                label = "AI Disable (Ignore Player)",
                default = 0,
                desc = "Keep AIs unaware of the player and clear active awareness (requires Enable Cheats)."
            },
            {
                type = "bool",
                var = "dt_ai_sleep",
                label = "AI Sleep (Toggle)",
                default = 0,
                desc = "Put all AIs to sleep (ai_sleep_all) when enabled and wake them (ai_wake_all) when disabled."
            },
            {
                type = "bool",
                var = "dt_zero_grav",
                label = "Zero Gravity",
                default = 0,
                desc = "Set player gravity to 0.0 via Physics.SetGravity (restores original gravity when disabled)."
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
                desc = "Toggle AI Disable (requires Enable Cheats)."
            },
            {
                type = "bind",
                filter = "kbm",
                label = "Toggle AI Sleep",
                command = "set dt_toggle_sleep 1",
                desc = "Toggle AI Sleep (ai_sleep_all / ai_wake_all)."
            },
            {
                type = "bind",
                filter = "kbm",
                label = "Toggle Noclip",
                command = "set dt_toggle_noclip 1",
                desc = "Toggle native noclip (requires Enable Cheats)."
            },
            {
                type = "bind",
                filter = "kbm",
                label = "Toggle Zero Gravity",
                command = "set dt_toggle_zerograv 1",
                desc = "Toggle Zero Gravity mid-mission."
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
