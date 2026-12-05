// Movement probe (one-shot per session). Demons must move with movement skills, not by walking,
// so we need the engine calls for action points, moves and tile paths. Checks candidate names only.
::BVDemonNight.MovementProbe <- {
	Done = false,

	function check( _label, _obj, _names )
	{
		if (_obj == null) { ::logInfo("[Demon Night][MoveProbe] " + _label + ": null"); return; }
		local present = [], missing = [];
		foreach (n in _names)
		{
			local ok = false;
			try { ok = (_obj[n] != null); } catch (e) {}
			if (ok) present.push(n); else missing.push(n);
		}
		::logInfo("[Demon Night][MoveProbe] " + _label + " present: " + ::BVDemonNight.Plan.join(present) + " | MISSING: " + ::BVDemonNight.Plan.join(missing));
	},

	function run( _unit )
	{
		if (this.Done || _unit == null) return;
		this.Done = true;
		try
		{
			this.check("unit", _unit, [ "getActionPoints", "getCurrentProperties", "setActionPoints", "getFatigue", "setFatigue",
				"moveTo", "setTile", "getTile", "getPath", "canMove", "getMovementCost", "getSkills", "isPlacedOnMap", "getMovementSpeed" ]);
			local p = _unit.getCurrentProperties();
			this.check("unit.properties", p, [ "ActionPoints", "CurrentActionPoints", "MaxActionPoints", "Fatigue", "MaxFatigue", "MovementSpeed", "Initiative" ]);
		}
		catch (e) { ::logInfo("[Demon Night][MoveProbe] unit: " + e); }
		try
		{
			this.check("Tactical.navigator", ::Tactical, [ "getNavigator", "getAutoRetreat", "getTurnSequenceBar" ]);
			local nav = ::World.getNavigator();
			this.check("World.navigator", nav, [ "findPath", "createSettings", "getCostTo", "getPath", "getDistanceTo" ]);
			local t = _unit.getTile();
			this.check("tile", t, [ "hasNextTile", "getNextTile", "getDistanceTo", "IsEmpty", "Level", "Type", "getMovementCostTo", "IsVisibleForEntity" ]);
		}
		catch (e) { ::logInfo("[Demon Night][MoveProbe] nav: " + e); }
	}
};
