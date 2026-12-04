// Stage 2 (planner): pure functions that decide WHAT attacks and WHERE it ring-spawns.
// No entities are created here. The spawn step (milestone 2b) consumes this plan.
// Anything marked VERIFY depends on an engine value that is not yet confirmed in the logs.
::BVDemonNight.Plan <- {

	// Moon roster. Upper names are placeholders until the designer confirms them (VERIFY).
	Moons = {
		lower = [ "enmu", "rui", "kaigaku", "lower_4", "lower_5", "lower_6" ],
		upper = [ "upper_1", "upper_2", "upper_3", "upper_4", "upper_5", "daki_gyutaro" ],
	},

	// Ordinary squad size grows with the company, capped. VERIFY against play.
	function squadSize( _valkyries )
	{
		local n = 4 + _valkyries;
		if (n < 4) n = 4;
		if (n > 14) n = 14;
		return n;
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
	function build( _plan, _day, _valkyries )
	{
		local squad = this.squadSize(_valkyries);
		return {
			squad = squad,
			ordinaryHP = this.ordinaryHP(_day),
			shadows = this.shadowCount(_valkyries),
			ring = this.ringOffsets(squad, _day),
			moons = _plan.Moons,
			muzan = _plan.Muzan,
			doubleUpper = (_day >= ::BVDemonNight.Config.DoubleUpperFromDay && ::BVDemonNight.Config.DoubleUpperChance > 0.0),
		};
	}
};
