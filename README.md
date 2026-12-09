# Director Tools (`ae_dt.kpf`)

**Author:** Aftonstjarna

Adds video capture and sandbox toggles (**Godmode**, **AI Disable**, **AI Sleep (Toggle)**, **Noclip**, **Zero Gravity**, and **Superspeed**) for *Thief: The Dark Project Remastered* without Cheat Engine, memory hooks, or achievement-locking engine cheat flags, with built-in **[Mod Configuration Menu (MCM)](https://github.com/Aftonstjarna/thief-mcm)** support.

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
| `dt_godmode <0\|1>` | `0` | Prevent death (`SlayResult` no-effect `3`) and keep `HitPoints` topped up to full without altering `MAX_HP` (restores original values when disabled). |
| `dt_ai_disable <0\|1>` | `0` | Blind and deafen all AIs (`AI_Vision` / `AI_Hearing` `0`), cap `AI_AlertCap` to `0`, and clear active AI awareness links (restores original AI properties when disabled). |
| `dt_ai_sleep <0\|1>` | `0` | Put all AIs to sleep (`ai_sleep_all`) when `1` and wake them (`ai_wake_all`) when `0`. |
| `dt_noclip <0\|1>` | `0` | Free-flight noclip through walls, floors, and ceilings in camera direction (`WASD` / Left Stick fly, `Space` / Jump up, `C`/`Ctrl` / Crouch down, `Shift` fast, Mouse / Right Stick look). |
| `dt_zero_grav <0\|1>` | `0` | Set player gravity to `0.0` via `Physics.SetGravity` while keeping world collisions. |
| `dt_speed_enabled <0\|1>` | `0` | Apply the Superspeed movement multiplier. |
| `dt_speed_mult <100..500>` | `200` | Movement speed percentage when Superspeed is active (`200` = `2.0x`). |
| `dt_notify <0\|1>` | `1` | Show brief `[Director] ...` HUD messages when using hotkeys. |

### Hotkeys (`user.bnd`)

Both keyboard/mouse and gamepad hotkeys can be rebound in **Extras** → **Mod Config** → **Director Tools**, or added manually to `user.bnd`:

```text
bind <key> "set dt_toggle_god 1"       ; Toggle Godmode
bind <key> "set dt_toggle_ai 1"        ; Toggle AI Disable
bind <key> "set dt_toggle_sleep 1"     ; Toggle AI Sleep
bind <key> "set dt_toggle_noclip 1"    ; Toggle Noclip (Free Flight)
bind <key> "set dt_toggle_zerograv 1"  ; Toggle Zero Gravity
bind <key> "set dt_toggle_speed 1"     ; Toggle Superspeed
```

## Changelog

### v1.0.0
- Initial release: standalone `.kpf` video/sandbox toolkit featuring Godmode (`SlayResult 3`, `HitPoints` refill, and terminal fall-velocity cap without altering `MAX_HP` or HUD shields/light gem), AI Disable (`AI_Vision` / `AI_Hearing` `0`, `AI_AlertCap` capped to `0`, and awareness/attack/target link clearing with original state restore), AI Sleep toggle (`ai_sleep_all` / `ai_wake_all`), free-flight Noclip (3D camera-directed flight through walls/floors/ceilings with `WASD`/Left Stick, `Space` up, `C`/`Ctrl` down, `Shift` boost), Zero Gravity (`Physics.SetGravity`), configurable Superspeed (`100%`–`500%`), optional HUD toggle notices, and built-in Mod Configuration Menu (MCM) registration with keyboard/mouse and gamepad hotkeys.

## AI Notice

This mod and its documentation were created with AI assistance; the maintainer reviews and playtests all output.
