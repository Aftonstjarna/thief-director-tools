// Director Tools (director_tools.nut)
// Provides Godmode, AI Disable, AI Sleep (Toggle), Noclip flight, Zero Gravity,
// and Superspeed toggles & hotkeys for video capture and sandbox play.

if ("g_DtOverlayHandler" in getroottable() && g_DtOverlayHandler != null) {
	try {
		DarkOverlay.RemoveHandler(g_DtOverlayHandler);
	} catch (e) {
	}
	g_DtOverlayHandler = null;
}

g_DtPollTimer <- null;
g_DtLastPollTime <- -1;
g_DtGodActive <- false;
g_DtOrigMaxHP <- 16;
g_DtOrigHP <- 16;
g_DtOrigSlayResult <- 0;
g_DtHadSlayResult <- false;
g_DtAiDisabled <- false;
g_DtAiCleanupDone <- false;
g_DtSuspendedForSave <- false;
g_DtAiSleepActive <- false;
g_DtNoclipActive <- false;
g_DtNoclipPos <- vector(0, 0, 0);
g_DtNoclipLastTime <- 0;
g_DtNoclipKeys <- {
	fwd = false,
	back = false,
	left = false,
	right = false,
	up = false,
	down = false,
	boost = false
};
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

function Dt_GetVelocity(obj) {
	try {
		if (Property.Possessed(obj, "PhysState")) {
			return Property.Get(obj, "PhysState", "Velocity");
		}
	} catch (e) {
	}
	return vector(0, 0, 0);
}

function Dt_SetVelocity(obj, v) {
	try {
		Property.Set(obj, "PhysState", "Velocity", v);
	} catch (e) {
	}
}

function Dt_GetControlVelocity(obj) {
	try {
		if (Property.Possessed(obj, "PhysControl")) {
			return Property.Get(obj, "PhysControl", "Velocity");
		}
	} catch (e) {
	}
	return vector(0, 0, 0);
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
			if (!Property.Possessed(player, "HitPoints") || Property.Get(player, "HitPoints") < g_DtOrigMaxHP) {
				Property.Set(player, "HitPoints", "", g_DtOrigMaxHP);
			}
			if (!g_DtNoclipActive) {
				local vel = Dt_GetVelocity(player);
				if (vel.z < -22.0) {
					Dt_SetVelocity(player, vector(vel.x, vel.y, -22.0));
				}
			}
		} else if (g_DtGodActive) {
			if (g_DtHadSlayResult) {
				Property.Set(player, "SlayResult", "", g_DtOrigSlayResult);
			} else if (Property.Possessed(player, "SlayResult")) {
				Property.Remove(player, "SlayResult");
			}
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
				local ai = 0;
				try {
					local linkObj = sLink(l);
					ai = (linkObj.dest == player) ? linkObj.source : linkObj.dest;
				} catch (e) {
				}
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

function Dt_EnsureAiDisabledMetaProp() {
	local mp = Object.Named("M-DtAiDisabled");
	if (mp == 0 || !Object.Exists(mp)) {
		return 0;
	}
	try {
		if (!Property.Possessed(mp, "AI_Vision") || Property.Get(mp, "AI_Vision") != 0) {
			Property.Set(mp, "AI_Vision", "", 0);
		}
		if (!Property.Possessed(mp, "AI_Hearing") || Property.Get(mp, "AI_Hearing") != 0) {
			Property.Set(mp, "AI_Hearing", "", 0);
		}
		if (!Property.Possessed(mp, "AI_AlertCap") ||
			Property.Get(mp, "AI_AlertCap", "Max level") != 0 ||
			Property.Get(mp, "AI_AlertCap", "Min level") != 0 ||
			Property.Get(mp, "AI_AlertCap", "Min relax after peak") != 0) {
			Property.Set(mp, "AI_AlertCap", "Max level", 0);
			Property.Set(mp, "AI_AlertCap", "Min level", 0);
			Property.Set(mp, "AI_AlertCap", "Min relax after peak", 0);
		}
	} catch (e) {
		print("[DirectorTools] EnsureAiDisabledMetaProp error: " + e);
	}
	return mp;
}

function Dt_SyncAiDisable(enabled) {
	local player = Object.Named("Player");
	if (player == 0 || !Object.Exists(player)) {
		return;
	}
	try {
		if (enabled) {
			if (!g_DtAiDisabled) {
				local mp = Dt_EnsureAiDisabledMetaProp();
				local count = 0;
				local creatureArch = Object.Named("Creature");
				for (local id = 1; id <= 4096; id++) {
					if (!Object.Exists(id) || id == player) {
						continue;
					}
					local isAi = Property.Possessed(id, "AI") || Property.Possessed(id, "AI_Team") || (creatureArch != 0 && Object.InheritsFrom(id, creatureArch));
					if (!isAi) {
						continue;
					}
					try {
						if (mp != 0 && !Object.HasMetaProperty(id, mp)) {
							Object.AddMetaProperty(id, mp);
						}
						AI.ClearAlertness(id);
						count++;
					} catch (e) {
						print("[DirectorTools] AI Disable obj " + id + " error: " + e);
					}
				}
				try {
					Debug.Command("ai_forget_player", "");
				} catch (e) {
				}
				print("[DirectorTools] AI Disable: suppressed " + count + " AIs");
				g_DtAiDisabled = true;
				g_DtAiCleanupDone = false;
			}
			Dt_ClearPlayerAwareness(player);
		} else if (g_DtAiDisabled || !g_DtAiCleanupDone) {
			local mp = Object.Named("M-DtAiDisabled");
			if (mp != 0 && Object.Exists(mp)) {
				for (local id = 1; id <= 4096; id++) {
					if (!Object.Exists(id)) {
						continue;
					}
					try {
						while (Object.HasMetaProperty(id, mp)) {
							Object.RemoveMetaProperty(id, mp);
						}
					} catch (e) {
						print("[DirectorTools] AI Restore obj " + id + " error: " + e);
					}
				}
			}
			g_DtAiDisabled = false;
			g_DtAiCleanupDone = true;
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

function Dt_ResetNoclipKeys() {
	g_DtNoclipKeys.fwd = false;
	g_DtNoclipKeys.back = false;
	g_DtNoclipKeys.left = false;
	g_DtNoclipKeys.right = false;
	g_DtNoclipKeys.up = false;
	g_DtNoclipKeys.down = false;
	g_DtNoclipKeys.boost = false;
}

function Dt_SyncNoclip(enabled) {
	local player = Object.Named("Player");
	if (player == 0 || !Object.Exists(player)) {
		return;
	}
	try {
		if (enabled) {
			if (!g_DtNoclipActive) {
				g_DtNoclipActive = true;
				g_DtNoclipPos = Object.Position(player);
				g_DtNoclipLastTime = Engine.SimTime();
				Dt_ResetNoclipKeys();
				Dt_SetVelocity(player, vector(0, 0, 0));
			}
		} else if (g_DtNoclipActive) {
			g_DtNoclipActive = false;
			Dt_ResetNoclipKeys();
		}
		Dt_SyncGravity(player);
	} catch (e) {
		print("[DirectorTools] Noclip error: " + e);
	}
}

function Dt_StepNoclip() {
	if (!g_DtNoclipActive) {
		return;
	}
	local player = Object.Named("Player");
	if (player == 0 || !Object.Exists(player) || Engine.SimTime() <= 0) {
		return;
	}
	local now = Engine.SimTime();
	local dt = (now - g_DtNoclipLastTime) / 1000.0;
	g_DtNoclipLastTime = now;
	if (dt < 0.0) dt = 0.0;
	if (dt > 0.05) dt = 0.05;

	local facing = Camera.GetFacing();
	local deg2rad = 3.141592653589793 / 180.0;
	local pitch = facing.y * deg2rad;
	local yaw = facing.z * deg2rad;
	local forward = vector(
		cos(pitch) * cos(yaw),
		cos(pitch) * sin(yaw),
		-sin(pitch)
	);
	local right = forward.Cross(vector(0, 0, 1));
	if (right.Length() > 0.0001) {
		right = right.GetNormalized();
	}
	local up = vector(0, 0, 1);

	local curPos = Object.Position(player);
	local delta = curPos - g_DtNoclipPos;
	local vel = Dt_GetVelocity(player);
	local ctrlVel = Dt_GetControlVelocity(player);

	local move = vector(0, 0, 0);
	if (g_DtNoclipKeys.fwd) move = move + forward;
	if (g_DtNoclipKeys.back) move = move - forward;
	if (g_DtNoclipKeys.right) move = move + right;
	if (g_DtNoclipKeys.left) move = move - right;
	if (g_DtNoclipKeys.up) move = move + up;
	if (g_DtNoclipKeys.down) move = move - up;

	if (!g_DtNoclipKeys.fwd && !g_DtNoclipKeys.back && !g_DtNoclipKeys.left && !g_DtNoclipKeys.right) {
		local inputVec = (ctrlVel.Length() > 0.05) ? ctrlVel : ((vel.Length() > 0.05) ? vel : delta);
		local horizFwd = vector(cos(yaw), sin(yaw), 0);
		local fwdAmt = inputVec.x * horizFwd.x + inputVec.y * horizFwd.y;
		local rightAmt = inputVec.x * right.x + inputVec.y * right.y;
		if ((fwdAmt * fwdAmt + rightAmt * rightAmt) > 0.0001) {
			local stickDir = (forward * fwdAmt) + (right * rightAmt);
			move = move + stickDir.GetNormalized();
		}
	}

	if (!g_DtNoclipKeys.up && !g_DtNoclipKeys.down) {
		if (vel.z > 0.5 || delta.z > 0.01) {
			move = move + up;
		}
		local eyeH = Camera.GetPosition().z - curPos.z;
		if (eyeH < 1.5) {
			move = move - up;
		}
	}

	if (move.Length() > 0.001) {
		move = move.GetNormalized();
		local speed = g_DtNoclipKeys.boost ? 45.0 : 18.0;
		if (g_DtSpeedActive && g_DtAppliedSpeedMult > 1.0) {
			speed *= g_DtAppliedSpeedMult;
		}
		g_DtNoclipPos = g_DtNoclipPos + (move * (speed * dt));
	}

	Object.Teleport(player, g_DtNoclipPos, Object.Facing(player));
	Dt_SetVelocity(player, vector(0, 0, 0));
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
		g_DtLastPollTime = Engine.SimTime();
	} catch (e) {
	}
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

function Dt_SuspendAllForCleanup() {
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
			g_DtSuspendedForSave = false;
			g_DtAiCleanupDone = false;
			ArmPollTimer();
			Dt_Poll();
		}
	}

	function OnDatabaseSave() {
		if (self != Object.Named("Player")) {
			return;
		}
		g_DtSuspendedForSave = true;
		Dt_SuspendAllForCleanup();
	}

	function OnDatabasePostSave() {
		if (self != Object.Named("Player")) {
			return;
		}
		g_DtSuspendedForSave = false;
		Dt_Poll();
	}

	function OnDatabasePostLoad() {
		if (self != Object.Named("Player")) {
			return;
		}
		g_DtSuspendedForSave = false;
		g_DtAiCleanupDone = false;
		ArmPollTimer();
		Dt_Poll();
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
		Dt_SuspendAllForCleanup();
	}

	function OnTimer() {
		if (message().name == "DtPoll") {
			g_DtPollTimer = null;
			if (!g_DtSuspendedForSave) {
				Dt_Poll();
			}
			ArmPollTimer();
		}
	}
}

class DirectorToolsOverlay extends IDarkOverlayHandler {
	function DrawHUD() {
		if (g_DtSuspendedForSave) {
			return;
		}
		local simTime = 0;
		try {
			simTime = Engine.SimTime();
		} catch (e) {
			simTime = 0;
		}
		if (g_DtLastPollTime < 0 || simTime < g_DtLastPollTime || simTime - g_DtLastPollTime >= 100) {
			Dt_Poll();
		}
		if (g_DtNoclipActive) {
			Dt_StepNoclip();
		}
	}

	function HandleKey(ch, keycode) {
		if (!g_DtNoclipActive) {
			return false;
		}
		local isDown = (keycode & KB_FLAG_DOWN) != 0;
		local code = keycode & ~KB_FLAG_DOWN;
		if (ch == ' ' || ch == 32) {
			g_DtNoclipKeys.up = isDown;
			return true;
		}
		if (ch == 'w' || ch == 'W') {
			g_DtNoclipKeys.fwd = isDown;
			return true;
		}
		if (ch == 's' || ch == 'S') {
			g_DtNoclipKeys.back = isDown;
			return true;
		}
		if (ch == 'a' || ch == 'A') {
			g_DtNoclipKeys.left = isDown;
			return true;
		}
		if (ch == 'd' || ch == 'D') {
			g_DtNoclipKeys.right = isDown;
			return true;
		}
		if (ch == 'c' || ch == 'C' || code == 29 || code == 157) {
			g_DtNoclipKeys.down = isDown;
			return true;
		}
		if (code == 42 || code == 54) {
			g_DtNoclipKeys.boost = isDown;
			return true;
		}
		return false;
	}
}

g_DtOverlayHandler <- DirectorToolsOverlay();
DarkOverlay.AddHandler(g_DtOverlayHandler);
print("[DirectorTools] Loaded.");
