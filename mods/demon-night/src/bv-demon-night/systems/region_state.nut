// Region tracking, night counter and attack schedule (milestone 1). State lives in ::World.Flags.
// Flags: region, pending_region, pending_since, nights, last_night_day, was_day, last_attack_night, muzan_done.
::BVDemonNight.Region <- {
	Lookup = null,
	Warned = {},
	NoSettlementApiWarned = false,
	function buildLookup()
	{
		local lookup = {};
		local terrain = ::Const.World.TerrainType;
		foreach (region, names in ::BVDemonNight.Config.RegionByTerrain)
		{
			foreach (name in names)
			{
				if (name in terrain) lookup[terrain[name]] <- region;
				else if (!(name in this.Warned))
				{
					this.Warned[name] <- true;
					::BVDemonNight.warn("Unknown terrain type name in config: " + name + " (check the probe log)");
				}
			}
		}
		this.Lookup = lookup;
	},
	// Returns "winter", "green", "desert", "neutral" or null (unmapped terrain: treated as neutral).
	function classify( _tile )
	{
		if (_tile == null) return null;
		if (this.Lookup == null) this.buildLookup();
		return _tile.Type in this.Lookup ? this.Lookup[_tile.Type] : null;
	},
	function isInsideTown()
	{
		try { return ::World.State.getCurrentTown() != null; }
		catch (e) { return false; }
	},
	// Near a settlement but not inside it.
	function isNearCity( _tile )
	{
		local near = ::BVDemonNight.setting("NearCityTiles");
		try
		{
			foreach (s in ::World.EntityManager.getSettlements())
				if (s != null && s.getTile() != null && s.getTile().getDistanceTo(_tile) <= near) return true;
		}
		catch (e)
		{
			if (!this.NoSettlementApiWarned)
			{
				this.NoSettlementApiWarned = true;
				::BVDemonNight.warn("Cannot enumerate settlements (" + e + "); near-city rule disabled");
			}
		}
		return false;
	},
	function hoursToSeconds( _hours )
	{
		return _hours / 24.0 * ::World.getTime().SecondsPerDay;
	},
	function resetRegion( _region )
	{
		local bv = ::BVDemonNight;
		bv.setFlag("region", _region);
		bv.setFlag("pending_region", "");
		bv.setFlag("pending_since", 0.0);
		bv.setFlag("nights", 0);
		bv.setFlag("last_attack_night", -999);
		bv.setFlag("muzan_done", false);
	},
	function updateRegion( _tile )
	{
		local bv = ::BVDemonNight;
		local cls = this.classify(_tile);
		local current = bv.getFlag("region", "");
		if (cls == null || cls == "neutral") return;
		local now = ::World.getTime().Time;
		if (current == "")
		{
			this.resetRegion(cls);
			bv.log("Region set: " + cls);
			return;
		}
		if (cls == current)
		{
			if (bv.getFlag("pending_region", "") != "") { bv.setFlag("pending_region", ""); bv.setFlag("pending_since", 0.0); }
			return;
		}
		if (bv.getFlag("pending_region", "") != cls)
		{
			bv.setFlag("pending_region", cls);
			bv.setFlag("pending_since", now);
			bv.log("Left " + current + ", now in " + cls + " (counter keeps running for " + bv.setting("RegionLeaveHours") + "h)");
			return;
		}
		if (now - bv.getFlag("pending_since", now) >= this.hoursToSeconds(bv.setting("RegionLeaveHours")))
		{
			bv.log("Region changed " + current + " -> " + cls + ": night counter reset (was " + bv.getFlag("nights", 0) + ")");
			this.resetRegion(cls);
		}
	},
	function stageFor( _night )
	{
		foreach (s in ::BVDemonNight.Config.Stages)
			if (_night >= s.MinNight && _night <= s.MaxNight) return s.ID;
		return "S1";
	},
	function moonCountFor( _night, _stage )
	{
		local cfg = ::BVDemonNight.Config;
		if (_stage == "S4") return cfg.Moons.len();
		if (_stage != "S3") return 0;
		local count = 0;
		foreach (row in cfg.MoonCountByNight)
			if (_night >= row[0]) count = row[1];
		return ::Math.min(count, cfg.Moons.len());
	},
	// Decides at nightfall. Returns a plan table or null.
	function decide( _night, _nearCity )
	{
		local bv = ::BVDemonNight;
		local interval = _nearCity ? 1 : bv.setting("AttackIntervalNights");
		local last = bv.getFlag("last_attack_night", -999);
		local due = last == -999 || _night - last >= interval;
		local stage = this.stageFor(_night);
		// The first night at or after MuzanNight always brings him, even if the schedule would skip it.
		if (_night >= bv.Config.MuzanNight && !bv.getFlag("muzan_done", false)) due = true;
		if (bv.setting("DebugForceNight") > 0) due = true;
		if (!due) return null;
		return {
			Night = _night,
			Region = bv.getFlag("region", ""),
			Stage = stage,
			Moons = this.moonCountFor(_night, stage),
			Muzan = stage == "S4",
			NearCity = _nearCity,
			Day = ::World.getTime().Days
		};
	},
	// True if any company member is a Battle Valkyrie (roster, reserve or wounded). Falls back to true with a warning
	// when the roster API cannot be read, so the gate never silently blocks attacks. Verify in the log.
	function hasValkyrie()
	{
		try
		{
			local roster = ::World.getPlayerRoster().getAll();
			foreach (b in roster)
			{
				local id = b.getBackground().getID();
				if (typeof id == "string" && id.find("valkyrie") != null) return true;
			}
			return false;
		}
		catch (e)
		{
			::BVDemonNight.warn("valkyrie check unavailable (" + e + "); assuming yes");
			return true;
		}
	},
	// Number of Battle Valkyries in the roster (0 if the API cannot be read; logged).
	function countValkyries()
	{
		try
		{
			local n = 0;
			foreach (b in ::World.getPlayerRoster().getAll())
			{
				local id = b.getBackground().getID();
				::logInfo("[Demon Night][Roster] name=" + b.getName() + " backgroundID=" + id);
				if (typeof id == "string" && id.find("valkyrie") != null) n++;
			}
			return n;
		}
		catch (e)
		{
			::BVDemonNight.warn("valkyrie count unavailable (" + e + ")");
			return 0;
		}
	},
	function onNightfall( _tile )
	{
		local bv = ::BVDemonNight;
		local days = ::World.getTime().Days;
		if (days == bv.getFlag("last_night_day", -1)) return;
		bv.setFlag("last_night_day", days);
		local region = bv.getFlag("region", "");
		if (region == "") { bv.log("Nightfall day " + days + ": no region yet"); return; }
		if (this.isInsideTown()) { bv.log("Nightfall day " + days + ": company is inside a town - no attack, counter unchanged"); return; }
		if (days < bv.setting("AttackStartDay") && bv.setting("DebugForceNight") <= 0) { bv.log("Nightfall day " + days + ": before day " + bv.setting("AttackStartDay") + " - no attack"); return; }
		if (bv.setting("RequireValkyrie") == true && !this.hasValkyrie()) { bv.log("Nightfall day " + days + ": no Battle Valkyrie in company - no attack"); return; }
		local night = bv.getFlag("nights", 0) + 1;
		local forced = bv.setting("DebugForceNight");
		if (forced > 0) night = forced;
		bv.setFlag("nights", night);
		local near = this.isNearCity(_tile);
		local plan = this.decide(night, near);
		if (plan == null)
		{
			bv.log("Nightfall day " + days + ", region " + region + ", night " + night + ": no attack this night (next in " + (bv.setting("AttackIntervalNights") - (night - bv.getFlag("last_attack_night", -999))) + ")");
			return;
		}
		bv.setFlag("last_attack_night", night);
		if (plan.Muzan) bv.setFlag("muzan_done", true);
		if (forced > 0) bv.Settings_resetForce();
		bv.Attack.onPlanned(plan);
	},
	function tick()
	{
		local bv = ::BVDemonNight;
		local player = ::World.State.getPlayer();
		if (player == null) return;
		local tile = player.getTile();
		if (tile == null) return;
		this.updateRegion(tile);
		local isDay = ::World.getTime().IsDaytime;
		// Daily heartbeat: proves the tick runs and shows the state a nightfall would use.
		local hbDay = ::World.getTime().Days;
		if (bv.getFlag("hb_day", -1) != hbDay)
		{
			bv.setFlag("hb_day", hbDay);
			::logInfo("[Demon Night][Tick] day=" + hbDay + " isDay=" + isDay + " region=" + bv.getFlag("region", "?") + " nights=" + bv.getFlag("nights", 0) + " lastNightDay=" + bv.getFlag("last_night_day", -1) + " valkyries=" + this.countValkyries());
		}
		if (!bv.hasFlag("was_day")) { bv.setFlag("was_day", isDay); return; }
		local wasDay = bv.getFlag("was_day", true);
		bv.setFlag("was_day", isDay);
		if (wasDay && !isDay) this.onNightfall(tile);
		if (!wasDay && isDay) bv.Demon.dawnCleanup();
		bv.Demon.chaseLog();
	}
};

// One-shot force: reset the MSU setting after it has been used.
::BVDemonNight.Settings_resetForce <- function()
{
	try { ::BVDemonNight.Mod.ModSettings.getSetting("DebugForceNight").set(0); }
	catch (e) { ::BVDemonNight.warn("Could not reset DebugForceNight: " + e); }
};

// Attack hand-off. Milestone 1 only logs; milestone 2 replaces onPlanned with the real spawn.
::BVDemonNight.Attack <- {
	function onPlanned( _plan )
	{
		local bv = ::BVDemonNight;
		local text = "ATTACK PLANNED night " + _plan.Night + ", region " + _plan.Region + ", stage " + _plan.Stage
			+ ", moons " + _plan.Moons + (_plan.Muzan ? ", MUZAN" : "") + (_plan.NearCity ? ", near city" : "");
		::logInfo("[Demon Night] " + text + (bv.setting("DryRun") == true ? " (dry run)" : ""));
		try
		{
			local day = ::World.getTime().Days;
			local vk = bv.Region.countValkyries();
			local others = 0;
			try { others = ::World.getPlayerRoster().getSize() - vk; } catch (e) {}
			if (others < 0) others = 0;
			local b = bv.Plan.build(_plan, day, vk, others);
			::logInfo("[Demon Night][Plan] day=" + day + " valkyries=" + vk + " squad=" + b.squad + " ordinaryHP=" + b.ordinaryHP + " shadows=" + b.shadows + " doubleUpper=" + b.doubleUpper + " ringTiles=" + b.ring.len());
		}
		catch (e) { bv.warn("plan build failed: " + e); }
		bv.SpawnProbe.run();
		if (bv.setting("DryRun") == true) return;
		try
		{
			local day2 = ::World.getTime().Days;
			local vk2 = bv.Region.countValkyries();
			local others2 = 0;
			try { others2 = ::World.getPlayerRoster().getSize() - vk2; } catch (e) {}
			if (others2 < 0) others2 = 0;
			local b2 = bv.Plan.build(_plan, day2, vk2, others2);
			bv.Demon.spawnAttack(b2.squad, day2);
			return;
		}
		catch (e) { bv.warn("attack spawn failed: " + e); }
		bv.warn("Spawning is not implemented yet (milestone 2); nothing was spawned");
	}
};
