# Director Tools (`ae_dt.kpf`)

**Author:** Aftonstjarna

Adds video capture and sandbox toggles (**Godmode**, **AI Disable**, **AI Sleep**, **Noclip**, **Fly**, and **Superspeed**) for *Thief: The Dark Project Remastered* without Cheat Engine or memory hooks, with built-in **[Mod Configuration Menu (MCM)](https://github.com/Aftonstjarna/thief-mcm)** support.

All options default to **Off** and only take effect while enabled.

## Installation

1. Open your *Thief: The Dark Project Remastered* install folder
   (In Steam: right-click the game → **Manage** → **Browse local files**).
2. Copy `ae_dt.kpf` into the `mods/` folder.
3. Launch the game, open **Extras** → **Mods**, enable **Director Tools**, and
   click **Apply**.
   *(Alternatively, add `kpf:/mods/ae_dt` to `mod_path` in `cam_user.cfg`.)*

No `local/` folder setup or `-local` launch option is needed.

## Configuration (Optional)

If you have **[Mod Configuration Menu (MCM)](https://github.com/Aftonstjarna/thief-mcm)**
installed, all toggles and hotkeys appear automatically under **Extras** →
**Mod Config** → **Director Tools**.

You can also configure settings manually in `cam_user.cfg` or `user.cfg` inside
your Saved Games config folder (one per line, space-separated):

- **Windows:**
  ```text
  %USERPROFILE%\Saved Games\Nightdive Studios\Thief Remastered\
  ```
- **Linux / SteamOS (Proton):**
  ```text
  ~/.local/share/Steam/steamapps/compatdata/4200960/pfx/drive_c/users/steamuser/Saved Games/Nightdive Studios/Thief Remastered/
  ```

### Settings (`cam_user.cfg`)

| Setting | Default | Description |
|---|---|---|
| `dt_godmode <0\|1>` | `0` | Restore player HP automatically on damage and during mission ticks. |
| `dt_ai_disable <0\|1>` | `0` | Keep AIs unaware of the player (`ai_aware_of_player 0`) and clear active awareness. |
| `dt_speed_enabled <0\|1>` | `0` | Apply the Superspeed movement multiplier. |
| `dt_speed_mult <100..500>` | `200` | Movement speed percentage when Superspeed is active (`200` = `2.0x`). |
| `dt_notify <0\|1>` | `1` | Show brief `[Director] ...` HUD messages when using hotkeys. |

### Hotkeys (`user.bnd`)

Add any desired bindings to `user.bnd`:

```text
bind <key> "set dt_toggle_god 1"     ; Toggle Godmode
bind <key> "set dt_toggle_ai 1"      ; Toggle AI Disable
bind <key> "set dt_toggle_sleep 1"   ; Sleep All AI
bind <key> "set dt_toggle_noclip 1"  ; Toggle Noclip
bind <key> "set dt_toggle_fly 1"     ; Toggle Fly
bind <key> "set dt_toggle_speed 1"   ; Toggle Superspeed
```

## Changelog

### v1.0.0
- Initial release: standalone `.kpf` video/sandbox toolkit featuring Godmode, AI Disable (`ai_aware_of_player 0` + `ai_forget_player`), AI Sleep (`ai_sleep_all`), Noclip, Fly, configurable Superspeed (`100%`–`500%`), optional HUD notices, and built-in Mod Configuration Menu (MCM) registration.

## AI Notice

This mod and its documentation were created with AI assistance; the maintainer reviews and playtests all output.
