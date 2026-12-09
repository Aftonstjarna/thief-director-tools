// Director Tools (director_tools.nut)
// Provides Godmode, AI Disable/Ignore, AI Sleep, Noclip, Fly, and Superspeed
// toggles & hotkeys for video capture and sandbox play.

if ("g_DtOverlayHandler" in getroottable() && g_DtOverlayHandler != null) {
	try {
		DarkOverlay.RemoveHandler(g_DtOverlayHandler);
	} catch (e) {
	}
	g_DtOverlayHandler = null;
}

g_DtPollTimer <- null;
g_DtAiDisabled <- false;
g_DtSpeedActive <- false;
g_DtAppliedSpeedMult <- 0.0;

function Dt_GetConfigInt(name, defaultVal) {
	if (Engine.ConfigIsDefined(name)) {
		local v = int_ref();
		if (Engine.ConfigGetInt(name, v)) {
			return v.tointeger();
		}
	}
	return defaultVal;
}

function Dt_Notify(msg) {
	if (Dt_GetConfigInt("dt_notify", 1) == 0) {
		return;
	}
	try {
		DarkUI.TextMessage("[Director] " + msg, 0, 2000);
	} catch (e) {
	}
}

function Dt_RestorePlayerHP() {
	local player = Object.Named("Player");
	if (player == 0) {
		return;
	}
	try {
		local maxHp = Property.Possessed(player, "MAX_HP") ? Property.Get(player, "MAX_HP") : 16;
		if (Property.Possessed(player, "HitPoints")) {
			local curHp = Property.Get(player, "HitPoints");
			if (curHp < maxHp) {
				Property.Set(player, "HitPoints", maxHp);
			}
		} else {
			Property.Set(player, "HitPoints", maxHp);
		}
	} catch (e) {
	}
}

function Dt_ClearPlayerAwareness() {
	local player = Object.Named("Player");
	if (player == 0) {
		return;
	}
	try {
		foreach (l in Link.GetAll("AIAwareness", 0, player)) {
			local ai = LinkDest(l) == player ? LinkSource(l) : LinkDest(l);
			if (ai != 0) {
				try {
					AI.ClearAlertness(ai);
				} catch (e) {
				}
			}
		}
	} catch (e) {
	}
}

function Dt_SetAiDisable(enabled) {
	if (enabled) {
		if (!g_DtAiDisabled) {
			try {
				Debug.Command("ai_aware_of_player", "0");
				Debug.Command("ai_forget_player", "");
			} catch (e) {
			}
			Dt_ClearPlayerAwareness();
			g_DtAiDisabled = true;
		}
	} else if (g_DtAiDisabled) {
		try {
			Debug.Command("ai_aware_of_player", "1");
		} catch (e) {
		}
		g_DtAiDisabled = false;
	}
}

function Dt_SyncSpeed() {
	local enabled = (Dt_GetConfigInt("dt_speed_enabled", 0) != 0);
	if (enabled) {
		local pct = Dt_GetConfigInt("dt_speed_mult", 200);
		if (pct < 100) pct = 100;
		if (pct > 500) pct = 500;
		local mult = pct / 100.0;
		if (!g_DtSpeedActive || g_DtAppliedSpeedMult != mult) {
			try {
				if (g_DtSpeedActive) {
					DrkInv.RemoveSpeedControl("DirectorToolsSpeed");
				}
				DrkInv.AddSpeedControl("DirectorToolsSpeed", mult, 1.0);
				g_DtSpeedActive = true;
				g_DtAppliedSpeedMult = mult;
			} catch (e) {
			}
		}
	} else if (g_DtSpeedActive) {
		try {
			DrkInv.RemoveSpeedControl("DirectorToolsSpeed");
		} catch (e) {
		}
		g_DtSpeedActive = false;
		g_DtAppliedSpeedMult = 0.0;
	}
}

function Dt_ToggleBoolVar(cfgVar, label) {
	local cur = (Dt_GetConfigInt(cfgVar, 0) != 0);
	local nextVal = cur ? 0 : 1;
	Debug.Command("set", cfgVar + " " + nextVal);
	Dt_Notify(label + ": " + (nextVal != 0 ? "ON" : "OFF"));
}

function Dt_Poll() {
	try {
		if (Engine.ConfigIsDefined("dt_toggle_god")) {
			Debug.Command("unset", "dt_toggle_god");
			Dt_ToggleBoolVar("dt_godmode", "Godmode");
		}
		if (Engine.ConfigIsDefined("dt_toggle_ai")) {
			Debug.Command("unset", "dt_toggle_ai");
			Dt_ToggleBoolVar("dt_ai_disable", "AI Disable");
		}
		if (Engine.ConfigIsDefined("dt_toggle_sleep")) {
			Debug.Command("unset", "dt_toggle_sleep");
			Debug.Command("ai_sleep_all", "");
			Dt_Notify("AI Sleep All triggered");
		}
		if (Engine.ConfigIsDefined("dt_toggle_noclip")) {
			Debug.Command("unset", "dt_toggle_noclip");
			Debug.Command("noclip", "");
			Dt_Notify("Toggled Noclip");
		}
		if (Engine.ConfigIsDefined("dt_toggle_fly")) {
			Debug.Command("unset", "dt_toggle_fly");
			Debug.Command("fly", "");
			Dt_Notify("Toggled Fly");
		}
		if (Engine.ConfigIsDefined("dt_toggle_speed")) {
			Debug.Command("unset", "dt_toggle_speed");
			Dt_ToggleBoolVar("dt_speed_enabled", "Superspeed");
		}

		if (Dt_GetConfigInt("dt_godmode", 0) != 0) {
			Dt_RestorePlayerHP();
		}
		Dt_SetAiDisable(Dt_GetConfigInt("dt_ai_disable", 0) != 0);
		Dt_SyncSpeed();
	} catch (e) {
		print("[DirectorTools] Poll error: " + e);
	}
}

class DirectorTools extends SqRootScript {
	function ArmPollTimer() {
		if (self != Object.Named("Player")) {
			return;
		}
		if (g_DtPollTimer != null) {
			try {
				KillTimer(g_DtPollTimer);
			} catch (e) {
			}
			g_DtPollTimer = null;
		}
		g_DtPollTimer = SetOneShotTimer("DtPoll", 0.1);
	}

	function OnBeginScript() {
		ArmPollTimer();
	}

	function OnSim() {
		if (message().starting) {
			ArmPollTimer();
			Dt_Poll();
		}
	}

	function OnDamage() {
		if (self == Object.Named("Player") && Dt_GetConfigInt("dt_godmode", 0) != 0) {
			Dt_RestorePlayerHP();
		}
	}

	function OnEndScript() {
		if (self != Object.Named("Player")) {
			return;
		}
		if (g_DtPollTimer != null) {
			try {
				KillTimer(g_DtPollTimer);
			} catch (e) {
			}
			g_DtPollTimer = null;
		}
		Dt_SetAiDisable(false);
		if (g_DtSpeedActive) {
			try {
				DrkInv.RemoveSpeedControl("DirectorToolsSpeed");
			} catch (e) {
			}
			g_DtSpeedActive = false;
			g_DtAppliedSpeedMult = 0.0;
		}
	}

	function OnTimer() {
		if (message().name == "DtPoll") {
			g_DtPollTimer = null;
			Dt_Poll();
			ArmPollTimer();
		}
	}
}

class DirectorToolsOverlay extends IDarkOverlayHandler {
	function DrawHUD() {
		Dt_Poll();
	}
}

g_DtOverlayHandler <- DirectorToolsOverlay();
DarkOverlay.AddHandler(g_DtOverlayHandler);
print("[DirectorTools] Loaded.");
