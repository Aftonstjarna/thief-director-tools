if mcm_registry and mcm_registry.register then
    mcm_registry.register({
        id = "director_tools",
        title = "Director Tools",
        subtitle = "Godmode, AI disable/sleep, zero-gravity fly, and superspeed for video capture",
        items = {
            { type = "header", label = "Cheats & Toggles (cam_user.cfg)" },
            {
                type = "bool",
                var = "dt_godmode",
                label = "Godmode",
                default = 0,
                desc = "Raise player MAX_HP and HitPoints to 10000 and refill on damage (restores original HP when toggled off)."
            },
            {
                type = "bool",
                var = "dt_ai_disable",
                label = "AI Disable (Ignore Player)",
                default = 0,
                desc = "Continuously clear AI alertness and awareness/attack/target links to the player."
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
                var = "dt_fly",
                label = "Fly (Zero Gravity)",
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
                desc = "Toggle AI Disable (Ignore Player) mid-mission."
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
                label = "Toggle Fly (Zero Gravity)",
                command = "set dt_toggle_fly 1",
                desc = "Toggle zero-gravity fly mid-mission."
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
