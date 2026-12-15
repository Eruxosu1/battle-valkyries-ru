// Stage 2 (planner): pure functions that decide WHAT attacks and WHERE it ring-spawns.
// No entities are created here. The spawn step (milestone 2b) consumes this plan.
// Anything marked VERIFY depends on an engine value that is not yet confirmed in the logs.
::BVDemonNight.Plan <- {

	// Moon roster. Upper names are placeholders until the designer confirms them (VERIFY).
	// Retired lower names are kept in World.Flags so a save never reuses a dead moon's name.
	function retiredNames()
	{
		local cur = ::World.Flags.get("mod_bv_demon_night.names.retired");
		return (typeof cur == "string" && cur.len() > 0) ? split(cur, ",") : [];
	},

	function retireName( _name )
	{
		local list = this.retiredNames();
		foreach (v in list) if (v == _name) return;
		list.push(_name);
		::World.Flags.set("mod_bv_demon_night.names.retired", this.join(list));
	},

	// Picks `_count` lower-moon names: not alive, not retired, not repeated. Deterministic from `_seed`.
	// Returns fewer names only if the pool is exhausted (logged by the caller).
	function pickLowerNames( _count, _alive, _seed )
	{
		local pool = ::BVDemonNight.Config.LowerMoonNamePool;
		local retired = this.retiredNames();
		local free = [];
		foreach (n in pool)
		{
			local taken = false;
			foreach (a in _alive) if (a == n) taken = true;
			foreach (r in retired) if (r == n) taken = true;
			if (!taken) free.push(n);
		}
		local out = [];
		local seed = _seed;
		while (out.len() < _count && free.len() > 0)
		{
			seed = (seed * 31 + 7) % 1000003;
			local i = seed % free.len();
			out.push(free[i]);
			free.remove(i);
		}
		return out;
	},

	// Ordinary squad size grows with the company, capped. VERIFY against play.
	// Demon count per encounter (design): wild 1.1 per valkyrie + 0.25 per other brother; clan 0.8 + 0.15.
	// Rounded like arithmetic with the threshold at .55 (3.5 -> 3, 3.6 -> 4): floor(x + 0.45).
	function demonCount( _valkyries, _brothers, _clan )
	{
		local rv = _clan ? 0.8 : 1.1;
		local rb = _clan ? 0.15 : 0.25;
		local x = _valkyries * rv + _brothers * rb;
		local n = ::Math.floor(x + 0.45).tointeger();
		if (n < 1) n = 1;
		return n;
	},

	function squadSize( _valkyries, _brothers = 0, _clan = false )
	{
		return this.demonCount(_valkyries, _brothers, _clan);
	},

	// Shadow valkyries: 2 per player valkyrie, capped.
	function shadowCount( _valkyries )
	{
		local n = ::BVDemonNight.Config.ShadowPerValkyrie * _valkyries;
		local cap = ::BVDemonNight.Config.ShadowCap;
		return n > cap ? cap : n;
	},

	// Demon HP multiplier from the difficulty ramp (day 30 -> 0.6, day 75 -> 1.0).
	function hpMultiplier( _day )
	{
		local r = ::BVDemonNight.Config.HPScale;
		if (_day <= r.StartDay) return r.StartMult;
		if (_day >= r.FullDay) return r.FullMult;
		local t = (_day - r.StartDay).tofloat() / (r.FullDay - r.StartDay).tofloat();
		return r.StartMult + (r.FullMult - r.StartMult) * t;
	},

	// Ordinary demons: capped HP, no inflation with company strength. Bosses are fixed.
	function ordinaryHP( _day )
	{
		local hp = ::BVDemonNight.Config.OrdinaryHPMax * this.hpMultiplier(_day);
		return hp.tointeger();
	},

	// Ring offsets around the company, evenly spread with a deterministic jitter.
	// Returns [ { dx, dy, dist }, ... ]. Converting offsets to tiles is VERIFY (map API).
	function ringOffsets( _count, _seed )
	{
		local ring = ::BVDemonNight.Config.SpawnRingTiles;
		local out = [];
		for (local i = 0; i < _count; i++)
		{
			local angle = (i * 6.2831853 / _count) + ((_seed * 7 + i * 13) % 100) * 0.01;
			local dist = ring[0] + ((_seed + i * 5) % (ring[1] - ring[0] + 1));
			out.push({ dx = (dist * cos(angle)).tointeger(), dy = (dist * sin(angle)).tointeger(), dist = dist });
		}
		return out;
	},

	// Round outcome rules (dawn, upper moon retreat). Pure, so the log can show each step.
	function roundPhase( _round )
	{
		local c = ::BVDemonNight.Config;
		if (_round >= c.DawnRound) return "dawn";
		if (_round >= c.MoonRetreatRound) return "upper_retreat";
		return "fight";
	},

	// Moon memory: which valkyries hurt a given moon. Stored as a primitive string in World.Flags.
	function rememberDanger( _moon, _valkyrieId )
	{
		local key = "mod_bv_demon_night.memory." + _moon;
		local cur = ::World.Flags.get(key);
		local list = (typeof cur == "string" && cur.len() > 0) ? split(cur, ",") : [];
		foreach (v in list) if (v == _valkyrieId) return;
		list.push(_valkyrieId);
		::World.Flags.set(key, ::BVDemonNight.Plan.join(list));
	},

	function dangerList( _moon )
	{
		local cur = ::World.Flags.get("mod_bv_demon_night.memory." + _moon);
		return (typeof cur == "string" && cur.len() > 0) ? split(cur, ",") : [];
	},

	function join( _list )
	{
		local s = "";
		foreach (i, v in _list) s += (i == 0 ? "" : ",") + v;
		return s;
	},

	// Full plan for one attack (used for the log now, for spawning in milestone 2b).
	function build( _plan, _day, _valkyries, _brothers = 0 )
	{
		local squad = this.squadSize(_valkyries, _brothers, false);
		::logInfo("[Demon Night][Plan] valkyries=" + _valkyries + " others=" + _brothers + " squad=" + squad + " (roster-based; check against the battle roster)");
		return {
			squad = squad,
			ordinaryHP = this.ordinaryHP(_day),
			shadows = this.shadowCount(_valkyries),
			ring = this.ringOffsets(squad, _day),
			moons = _plan.Moons,
			upperNames = ::BVDemonNight.Config.UpperMoonNames,
			lowerNames = this.pickLowerNames(::BVDemonNight.Config.LowerMoonSlots, [], _day),
			muzan = _plan.Muzan,
			doubleUpper = (_day >= ::BVDemonNight.Config.DoubleUpperFromDay && ::BVDemonNight.Config.DoubleUpperChance > 0.0),
		};
	}
};
