if mcm_registry and mcm_registry.register then
    mcm_registry.register({
        id = "director_tools",
        title = "Director Tools",
        subtitle = "Godmode, AI disable/sleep, noclip, zero gravity, and superspeed for video capture",
        items = {
            { type = "header", label = "Cheats & Toggles (cam_user.cfg)" },
            {
                type = "bool",
                var = "dt_godmode",
                label = "Godmode",
                default = 0,
                desc = "Prevent death (SlayResult no-effect) and keep HitPoints topped up to full without altering MAX_HP."
            },
            {
                type = "bool",
                var = "dt_ai_disable",
                label = "AI Disable",
                default = 0,
                desc = "Blind and deafen all AIs, cap their alertness to 0, and clear player awareness links (restores on disable)."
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
                var = "dt_noclip",
                label = "Noclip (Free Flight)",
                default = 0,
                desc = "Fly through walls, floors, and ceilings in camera direction (WASD/Left Stick fly, Space/Jump up, C/Ctrl/Crouch down, Shift fast, Mouse/Right Stick look)."
            },
            {
                type = "bool",
                var = "dt_zero_grav",
                label = "Zero Gravity",
                default = 0,
                desc = "Set player gravity to 0.0 via Physics.SetGravity while keeping world collisions."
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

            { type = "header", label = "Hotkeys - Keyboard / Mouse (user.bnd)" },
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
                desc = "Toggle AI Disable mid-mission."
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
                desc = "Toggle Noclip free flight mid-mission (WASD/Left Stick fly, Space/Jump up, C/Ctrl/Crouch down, Shift fast)."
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
            },

            { type = "header", label = "Gamepad Hotkeys (user.bnd)" },
            {
                type = "bind",
                filter = "gamepad",
                label = "Toggle Godmode (Gamepad)",
                command = "set dt_toggle_god 1",
                desc = "Toggle Godmode mid-mission."
            },
            {
                type = "bind",
                filter = "gamepad",
                label = "Toggle AI Disable (Gamepad)",
                command = "set dt_toggle_ai 1",
                desc = "Toggle AI Disable mid-mission."
            },
            {
                type = "bind",
                filter = "gamepad",
                label = "Toggle AI Sleep (Gamepad)",
                command = "set dt_toggle_sleep 1",
                desc = "Toggle AI Sleep (ai_sleep_all / ai_wake_all)."
            },
            {
                type = "bind",
                filter = "gamepad",
                label = "Toggle Noclip (Gamepad)",
                command = "set dt_toggle_noclip 1",
                desc = "Toggle Noclip free flight mid-mission (Left Stick flies in camera direction, Jump ascends, Crouch descends, Right Stick looks)."
            },
            {
                type = "bind",
                filter = "gamepad",
                label = "Toggle Zero Gravity (Gamepad)",
                command = "set dt_toggle_zerograv 1",
                desc = "Toggle Zero Gravity mid-mission."
            },
            {
                type = "bind",
                filter = "gamepad",
                label = "Toggle Superspeed (Gamepad)",
                command = "set dt_toggle_speed 1",
                desc = "Toggle Superspeed multiplier mid-mission."
            }
        }
    })
end
