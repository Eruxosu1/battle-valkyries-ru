// Dumps facts about the running game to log.html so the [verify] items in docs/ARCHITECTURE.md can be checked
// without decompiling vanilla scripts. Safe: every access is wrapped. Enabled by the DebugProbe setting.
::BVDemonNight.Probe <- {
	StaticDone = false,
	WorldDone = false,
	function dumpTable( _label, _table )
	{
		if (_table == null || typeof _table != "table") { ::logInfo("[Demon Night][Probe] " + _label + ": <missing>"); return; }
		local parts = [];
		foreach (k, v in _table)
		{
			local t = typeof v;
			parts.push(k + "=" + ((t == "integer" || t == "float" || t == "string" || t == "bool") ? v : t));
		}
		parts.sort();
		local line = "";
		foreach (p in parts) line += p + " ";
		::logInfo("[Demon Night][Probe] " + _label + " (" + parts.len() + "): " + line);
	},
	function dumpScripts( _label, _path )
	{
		try
		{
			local files = ::IO.scriptFilesInDirectory(_path);
			local names = [];
			foreach (f in files)
			{
				local s = f.tostring();
				local i = s.len() - 1;
				while (i >= 0 && s[i] != '/') --i;
				names.push(s.slice(i + 1));
			}
			names.sort();
			local line = "";
			foreach (n in names) line += n + " ";
			::logInfo("[Demon Night][Probe] " + _label + " (" + names.len() + "): " + line);
		}
		catch (e) { ::logInfo("[Demon Night][Probe] " + _label + ": unavailable (" + e + ")"); }
	},
	function hasMembers( _label, _object, _names )
	{
		local ok = [], missing = [];
		foreach (n in _names)
		{
			local found = false;
			try { found = (_object[n] != null); } catch (e) { found = false; }
			if (found) ok.push(n); else missing.push(n);
		}
		local a = "", b = "";
		foreach (n in ok) a += n + " ";
		foreach (n in missing) b += n + " ";
		::logInfo("[Demon Night][Probe] " + _label + " present: " + a + "| MISSING: " + b);
	},
	// Static facts: available as soon as the game scripts are loaded.
	function runStatic()
	{
		if (this.StaticDone || ::BVDemonNight.setting("DebugProbe") != true) return;
		this.StaticDone = true;
		::logInfo("[Demon Night][Probe] ---- static probe begin ----");
		try { this.dumpTable("Const.World.TerrainType", ::Const.World.TerrainType); } catch (e) { ::logInfo("[Demon Night][Probe] TerrainType error " + e); }
		try { this.dumpTable("Const.Tactical.TerrainType", ::Const.Tactical.TerrainType); } catch (e) {}
		try { this.dumpTable("Const.FactionType", ::Const.FactionType); } catch (e) {}
		try { this.dumpTable("Const.AI.Behavior.ID", ::Const.AI.Behavior.ID); } catch (e) { ::logInfo("[Demon Night][Probe] AI.Behavior.ID error " + e); }
		try { this.dumpTable("Const.AI.Behavior.Order", ::Const.AI.Behavior.Order); } catch (e) {}
		try { this.dumpTable("Const.MoraleState", ::Const.MoraleState); } catch (e) {}
		try { this.dumpTable("Const.Tactical.CombatResult", ::Const.Tactical.CombatResult); } catch (e) {}
		try { this.dumpTable("Const.SkillType", ::Const.SkillType); } catch (e) {}
		this.dumpScripts("ai/tactical/agents", "scripts/ai/tactical/agents/");
		this.dumpScripts("ai/tactical/behaviors", "scripts/ai/tactical/behaviors/");
		this.dumpScripts("ai/world/orders", "scripts/ai/world/orders/");
		this.dumpScripts("entity/world/parties", "scripts/entity/world/parties/");
		this.dumpScripts("skills/perks (first look)", "scripts/skills/perks/");
		this.dumpScripts("states", "scripts/states/");
		::logInfo("[Demon Night][Probe] ---- static probe end ----");
	},
	// World facts: need a loaded campaign. Called from the first world tick.
	function runWorld()
	{
		if (this.WorldDone || ::BVDemonNight.setting("DebugProbe") != true) return;
		this.WorldDone = true;
		::logInfo("[Demon Night][Probe] ---- world probe begin ----");
		try { this.hasMembers("World.State", ::World.State, ["getCurrentTown", "getPlayer", "getCombatStartTime", "setPause", "isPaused", "getWorldScreen", "startScriptedCombat", "showCombatDialog"]); } catch (e) { ::logInfo("[Demon Night][Probe] World.State error " + e); }
		try { this.hasMembers("World.EntityManager", ::World.EntityManager, ["getSettlements", "getLocations", "getAllEntitiesAtPos"]); } catch (e) {}
		try { this.hasMembers("World.FactionManager", ::World.FactionManager, ["getFactionOfType", "getFaction"]); } catch (e) {}
		try
		{
			local t = ::World.getTime();
			::logInfo("[Demon Night][Probe] World.getTime keys: Days=" + t.Days + " Time=" + t.Time + " SecondsPerDay=" + t.SecondsPerDay + " IsDaytime=" + t.IsDaytime);
		}
		catch (e) { ::logInfo("[Demon Night][Probe] getTime error " + e); }
		try
		{
			local tile = ::World.State.getPlayer().getTile();
			::logInfo("[Demon Night][Probe] player tile type=" + tile.Type);
		}
		catch (e) {}
		::logInfo("[Demon Night][Probe] ---- world probe end ----");
	},
	// Tactical facts: called at the first damage event of a battle (needs an actor).
	TacticalDone = false,
	function runTactical( _actor )
	{
		if (this.TacticalDone || ::BVDemonNight.setting("DebugProbe") != true) return;
		this.TacticalDone = true;
		::logInfo("[Demon Night][Probe] ---- tactical probe begin ----");
		try { this.hasMembers("actor", _actor, ["isAbleToDie", "setIsAbleToDie", "setHitpoints", "getHitpoints", "getHitpointsMax", "getArmor", "getArmorMax", "isAlliedWithPlayer", "isPlayerControlled", "getMoraleState", "setMoraleState", "kill", "die", "removeFromMap", "getAIAgent", "setAIAgent", "getSkills", "getFlags", "getTile"]); } catch (e) { ::logInfo("[Demon Night][Probe] actor error " + e); }
		try { this.hasMembers("Tactical", ::Tactical, ["spawnEntity", "getTileByCoordinates", "getTile", "isActive", "State", "Entities", "TurnSequenceBar", "getNextTile"]); } catch (e) {}
		try { this.hasMembers("Tactical.TurnSequenceBar", ::Tactical.TurnSequenceBar, ["getCurrentRound", "getActiveEntity", "getEntityOrder"]); } catch (e) {}
		try { this.hasMembers("Tactical.Entities", ::Tactical.Entities, ["getAllInstances", "getInstancesOfFaction", "getHostilesNum", "getFactionActors", "checkCombatFinished", "setLastCombatResult"]); } catch (e) {}
		try { this.hasMembers("Tactical.State", ::Tactical.State, ["isScenarioMode", "gatherLoot", "m", "onBattleEnded", "checkScenarioSpecificVictory"]); } catch (e) {}
		::logInfo("[Demon Night][Probe] ---- tactical probe end ----");
	}
};
