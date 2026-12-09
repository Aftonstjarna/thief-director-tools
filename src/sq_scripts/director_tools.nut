// Director Tools (director_tools.nut)
// Provides Godmode, AI Disable (Neutral Team), AI Sleep (Toggle), Noclip,
// Zero Gravity, and Superspeed toggles & hotkeys for video capture and sandbox play.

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
g_DtOrigSlayResult <- 0;
g_DtHadSlayResult <- false;
g_DtAiDisabled <- false;
g_DtHadAiTeam <- false;
g_DtOrigAiTeam <- 0;
g_DtAiSleepActive <- false;
g_DtNoclipActive <- false;
g_DtHadCollisionType <- false;
g_DtOrigCollisionType <- 1;
g_DtZeroGravActive <- false;
g_DtZeroGravApplied <- false;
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
		print("[DirectorTools] TextMessage error: " + e);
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
				g_DtHadSlayResult = Property.Possessed(player, "SlayResult");
				g_DtOrigSlayResult = g_DtHadSlayResult ? Property.Get(player, "SlayResult") : 0;
				g_DtGodActive = true;
			}
			if (!Property.Possessed(player, "SlayResult") || Property.Get(player, "SlayResult") != 3) {
				Property.Set(player, "SlayResult", "", 3);
			}
			if (!Property.Possessed(player, "MAX_HP") || Property.Get(player, "MAX_HP") < 10000) {
				Property.Set(player, "MAX_HP", "", 10000);
			}
			if (!Property.Possessed(player, "HitPoints") || Property.Get(player, "HitPoints") < 10000) {
				Property.Set(player, "HitPoints", "", 10000);
			}
		} else if (g_DtGodActive) {
			if (g_DtHadSlayResult) {
				Property.Set(player, "SlayResult", "", g_DtOrigSlayResult);
			} else if (Property.Possessed(player, "SlayResult")) {
				Property.Remove(player, "SlayResult");
			}
			Property.Set(player, "MAX_HP", "", g_DtOrigMaxHP);
			Property.Set(player, "HitPoints", "", g_DtOrigHP);
			g_DtGodActive = false;
		}
	} catch (e) {
		print("[DirectorTools] Godmode error: " + e);
	}
}

function Dt_ClearPlayerAwareness(player) {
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
			print("[DirectorTools] ClearAwareness error (" + lt + "): " + e);
		}
	}
}

function Dt_SyncAiDisable(enabled) {
	local player = Object.Named("Player");
	if (player == 0) {
		return;
	}
	try {
		if (enabled) {
			if (!g_DtAiDisabled) {
				g_DtHadAiTeam = Property.Possessed(player, "AI_Team");
				g_DtOrigAiTeam = g_DtHadAiTeam ? Property.Get(player, "AI_Team") : 1;
				g_DtAiDisabled = true;
			}
			if (!Property.Possessed(player, "AI_Team") || Property.Get(player, "AI_Team") != 0) {
				Property.Set(player, "AI_Team", "", 0);
			}
			Dt_ClearPlayerAwareness(player);
		} else if (g_DtAiDisabled) {
			if (g_DtHadAiTeam) {
				Property.Set(player, "AI_Team", "", g_DtOrigAiTeam);
			} else if (Property.Possessed(player, "AI_Team")) {
				Property.Remove(player, "AI_Team");
			}
			g_DtAiDisabled = false;
		}
	} catch (e) {
		print("[DirectorTools] AI Disable error: " + e);
	}
}

function Dt_SyncAiSleep(enabled) {
	if (enabled) {
		if (!g_DtAiSleepActive) {
			try {
				Debug.Command("ai_sleep_all", "");
				g_DtAiSleepActive = true;
			} catch (e) {
				print("[DirectorTools] ai_sleep_all error: " + e);
			}
		}
	} else if (g_DtAiSleepActive) {
		try {
			Debug.Command("ai_wake_all", "");
		} catch (e) {
			print("[DirectorTools] ai_wake_all error: " + e);
		}
		g_DtAiSleepActive = false;
	}
}

function Dt_SyncGravity(player) {
	local wantZeroGrav = (g_DtZeroGravActive || g_DtNoclipActive);
	if (wantZeroGrav) {
		if (!g_DtZeroGravApplied) {
			try {
				g_DtOrigGravity = Physics.GetGravity(player);
			} catch (e) {
				g_DtOrigGravity = 1.0;
			}
			try {
				Physics.SetGravity(player, 0.0);
				g_DtZeroGravApplied = true;
			} catch (e) {
				print("[DirectorTools] SetGravity(0) error: " + e);
			}
		}
	} else if (g_DtZeroGravApplied) {
		try {
			Physics.SetGravity(player, g_DtOrigGravity);
		} catch (e) {
			print("[DirectorTools] Restore SetGravity error: " + e);
		}
		g_DtZeroGravApplied = false;
	}
}

function Dt_SyncNoclip(enabled) {
	local player = Object.Named("Player");
	if (player == 0) {
		return;
	}
	try {
		if (enabled) {
			if (!g_DtNoclipActive) {
				g_DtHadCollisionType = Property.Possessed(player, "CollisionType");
				g_DtOrigCollisionType = g_DtHadCollisionType ? Property.Get(player, "CollisionType") : 1;
				g_DtNoclipActive = true;
			}
			if (!Property.Possessed(player, "CollisionType") || Property.Get(player, "CollisionType") != 0) {
				Property.Set(player, "CollisionType", "", 0);
			}
		} else if (g_DtNoclipActive) {
			if (g_DtHadCollisionType) {
				Property.Set(player, "CollisionType", "", g_DtOrigCollisionType);
			} else if (Property.Possessed(player, "CollisionType")) {
				Property.Remove(player, "CollisionType");
			}
			g_DtNoclipActive = false;
		}
		Dt_SyncGravity(player);
	} catch (e) {
		print("[DirectorTools] Noclip error: " + e);
	}
}

function Dt_SyncZeroGrav(enabled) {
	local player = Object.Named("Player");
	if (player == 0) {
		return;
	}
	g_DtZeroGravActive = enabled;
	Dt_SyncGravity(player);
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
				print("[DirectorTools] AddSpeedControl error: " + e);
			}
		}
	} else if (g_DtSpeedActive) {
		try {
			DrkInv.RemoveSpeedControl("DirectorToolsSpeed");
		} catch (e) {
			print("[DirectorTools] RemoveSpeedControl error: " + e);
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
		if (Engine.ConfigIsDefined("dt_toggle_noclip")) {
			Debug.Command("unset", "dt_toggle_noclip");
			Dt_ToggleBoolVar("dt_noclip", "Noclip");
		}
		if (Engine.ConfigIsDefined("dt_toggle_zerograv")) {
			Debug.Command("unset", "dt_toggle_zerograv");
			Dt_ToggleBoolVar("dt_zero_grav", "Zero Gravity");
		}
		if (Engine.ConfigIsDefined("dt_toggle_speed")) {
			Debug.Command("unset", "dt_toggle_speed");
			Dt_ToggleBoolVar("dt_speed_enabled", "Superspeed");
		}

		Dt_SyncGodmode(Dt_GetConfigInt("dt_godmode", 0) != 0);
		Dt_SyncAiDisable(Dt_GetConfigInt("dt_ai_disable", 0) != 0);
		Dt_SyncAiSleep(Dt_GetConfigInt("dt_ai_sleep", 0) != 0);
		Dt_SyncNoclip(Dt_GetConfigInt("dt_noclip", 0) != 0);
		Dt_SyncZeroGrav(Dt_GetConfigInt("dt_zero_grav", 0) != 0);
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
		Dt_SyncAiDisable(false);
		Dt_SyncAiSleep(false);
		Dt_SyncNoclip(false);
		Dt_SyncZeroGrav(false);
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
