// Director Tools (director_tools.nut)
// Provides Godmode, AI Disable (Ignore Player), AI Sleep (Toggle),
// Fly (Zero Gravity), and Superspeed toggles & hotkeys for video capture
// and sandbox play.

if ("g_DtOverlayHandler" in getroottable() && g_DtOverlayHandler != null) {
	try {
		DarkOverlay.RemoveHandler(g_DtOverlayHandler);
	} catch (e) {
	}
	g_DtOverlayHandler = null;
}

g_DtPollTimer <- null;
g_DtGodActive <- false;
g_DtOrigMaxHP <- 16;
g_DtOrigHP <- 16;
g_DtAiSleepActive <- false;
g_DtFlyActive <- false;
g_DtOrigGravity <- 1.0;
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

function Dt_SyncGodmode(enabled) {
	local player = Object.Named("Player");
	if (player == 0) {
		return;
	}
	try {
		if (enabled) {
			if (!g_DtGodActive) {
				local origMax = Property.Possessed(player, "MAX_HP") ? Property.Get(player, "MAX_HP") : 16;
				local origHp = Property.Possessed(player, "HitPoints") ? Property.Get(player, "HitPoints") : origMax;
				if (origMax <= 0) origMax = 16;
				if (origHp <= 0) origHp = origMax;
				g_DtOrigMaxHP = origMax;
				g_DtOrigHP = origHp;
				g_DtGodActive = true;
			}
			if (!Property.Possessed(player, "MAX_HP") || Property.Get(player, "MAX_HP") < 10000) {
				Property.Set(player, "MAX_HP", 10000);
			}
			if (!Property.Possessed(player, "HitPoints") || Property.Get(player, "HitPoints") < 10000) {
				Property.Set(player, "HitPoints", 10000);
			}
		} else if (g_DtGodActive) {
			Property.Set(player, "MAX_HP", g_DtOrigMaxHP);
			Property.Set(player, "HitPoints", g_DtOrigHP);
			g_DtGodActive = false;
		}
	} catch (e) {
	}
}

function Dt_TickAiDisable(enabled) {
	if (!enabled) {
		return;
	}
	local player = Object.Named("Player");
	if (player == 0) {
		return;
	}
	local linkTypes = ["AIAwareness", "AIAttack", "AITarget"];
	foreach (lt in linkTypes) {
		try {
			foreach (l in Link.GetAll(lt, 0, player)) {
				local ai = LinkDest(l) == player ? LinkSource(l) : LinkDest(l);
				if (ai != 0) {
					try {
						AI.ClearAlertness(ai);
					} catch (e) {
					}
				}
				try {
					Link.Destroy(l);
				} catch (e) {
				}
			}
		} catch (e) {
		}
	}
}

function Dt_SyncAiSleep(enabled) {
	if (enabled) {
		if (!g_DtAiSleepActive) {
			try {
				Debug.Command("ai_sleep_all", "");
				g_DtAiSleepActive = true;
			} catch (e) {
			}
		}
	} else if (g_DtAiSleepActive) {
		try {
			Debug.Command("ai_wake_all", "");
		} catch (e) {
		}
		g_DtAiSleepActive = false;
	}
}

function Dt_SyncFly(enabled) {
	local player = Object.Named("Player");
	if (player == 0) {
		return;
	}
	if (enabled) {
		if (!g_DtFlyActive) {
			try {
				g_DtOrigGravity = Physics.GetGravity(player);
			} catch (e) {
				g_DtOrigGravity = 1.0;
			}
			try {
				Physics.SetGravity(player, 0.0);
				g_DtFlyActive = true;
			} catch (e) {
			}
		}
	} else if (g_DtFlyActive) {
		try {
			Physics.SetGravity(player, g_DtOrigGravity);
		} catch (e) {
		}
		g_DtFlyActive = false;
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
			Dt_ToggleBoolVar("dt_ai_sleep", "AI Sleep");
		}
		if (Engine.ConfigIsDefined("dt_toggle_fly")) {
			Debug.Command("unset", "dt_toggle_fly");
			Dt_ToggleBoolVar("dt_fly", "Fly (Zero Gravity)");
		}
		if (Engine.ConfigIsDefined("dt_toggle_speed")) {
			Debug.Command("unset", "dt_toggle_speed");
			Dt_ToggleBoolVar("dt_speed_enabled", "Superspeed");
		}

		Dt_SyncGodmode(Dt_GetConfigInt("dt_godmode", 0) != 0);
		Dt_TickAiDisable(Dt_GetConfigInt("dt_ai_disable", 0) != 0);
		Dt_SyncAiSleep(Dt_GetConfigInt("dt_ai_sleep", 0) != 0);
		Dt_SyncFly(Dt_GetConfigInt("dt_fly", 0) != 0);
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
			Dt_SyncGodmode(true);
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
		Dt_SyncGodmode(false);
		Dt_SyncAiSleep(false);
		Dt_SyncFly(false);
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
