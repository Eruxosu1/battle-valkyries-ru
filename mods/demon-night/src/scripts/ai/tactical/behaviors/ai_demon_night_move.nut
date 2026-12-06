// Demon Night movement AI: a demon with no company unit next to it moves with its movement skills toward the
// company. Among all movement skills and free destination tiles it picks the tile closest to the nearest
// company unit. Movement is always through a skill (never a walk). Demons already touching the company do not move
// here: the melee and ranged behaviours handle that.
this.ai_demon_night_move <- this.inherit("scripts/ai/tactical/behavior", {
	m = {
		Pick = null
	},

	function create()
	{
		this.m.ID = this.Const.AI.Behavior.ID.DemonNightMove;
		this.m.Order = this.Const.AI.Behavior.Order.DemonNightMove;
		this.behavior.create();
	},

	function nearestCompanyDistance( _tile )
	{
		local best = 999;
		foreach (u in this.Tactical.Entities.getInstancesOfFaction(this.Const.Faction.Player))
		{
			local d = _tile.getDistanceTo(u.getTile());
			if (d < best) best = d;
		}
		return best;
	},

	// Every free tile within MaxRange of the demon (breadth first, bounded).
	function reachable( _origin, _maxRange )
	{
		local queue = [ _origin ];
		local seen = {};
		seen[_origin.ID] <- true;
		for (local i = 0; i < queue.len() && i < 220; i++)
		{
			local t = queue[i];
			for (local dir = 0; dir < 6; dir++)
			{
				if (!t.hasNextTile(dir)) continue;
				local n = t.getNextTile(dir);
				if (!(n.ID in seen) && _origin.getDistanceTo(n) <= _maxRange)
				{
					seen[n.ID] <- true;
					queue.push(n);
				}
			}
		}
		return queue;
	},

	// The actor reaches behaviours through a weak reference: `"m" in actor` is false for it, but `actor.m` works.
	// So test the field itself, guarded by try, instead of the membership of "m".
	function hasMoveSkills( _entity )
	{
		try { return ("MoveSkills" in _entity.m); } catch (e) { return false; }
	}

	function pick( _entity )
	{
		if (!this.hasMoveSkills(_entity))
		{
			::logInfo("[Demon Night][Move] pick exit: no MoveSkills");
			return null;
		}
		local origin = _entity.getTile();
		if (this.nearestCompanyDistance(origin) <= 1)
		{
			::logInfo("[Demon Night][Move] pick exit: adjacent to company");
			return null;
		}
		local best = null;
		local bestD = 999;
		foreach (skill in _entity.m.MoveSkills)
		{
			if (!skill.isUsable()) continue;
			foreach (t in this.reachable(origin, skill.m.MaxRange))
			{
				if (!skill.onVerifyTarget(origin, t)) continue;
				local d = this.nearestCompanyDistance(t);
				if (d < bestD) { bestD = d; best = { Skill = skill, Tile = t }; }
			}
		}
		// Equal distance is allowed: a sideways step to a better flank (the diagnostic showed fitting tiles at the same range).
		local here = this.nearestCompanyDistance(origin);
		if (best == null || bestD > here)
		{
			::logInfo("[Demon Night][Move] pick empty: " + _entity.getName() + " best=" + (best == null ? "null" : bestD) + " here=" + here);
			return null;
		}
		::logInfo("[Demon Night][Move] pick: " + _entity.getName() + " " + best.Skill.getName() + " to " + best.Tile.Coords.X + "," + best.Tile.Coords.Y + " dist " + bestD + " (here " + here + ")");
		return best;
	},

	// Why no movement: counts usable skills and candidate tiles (diagnostic only, called when pick() is empty).
	function diag( _entity )
	{
		if (!("MoveSkills" in _entity.m)) return "no MoveSkills";
		local origin = _entity.getTile();
		local usable = 0;
		local tiles = 0;
		local fits = 0;
		foreach (skill in _entity.m.MoveSkills)
		{
			if (!skill.isUsable()) continue;
			usable++;
			foreach (t in this.reachable(origin, skill.m.MaxRange))
			{
				tiles++;
				if (skill.onVerifyTarget(origin, t)) fits++;
			}
		}
		local best = 999;
		foreach (skill in _entity.m.MoveSkills)
		{
			if (!skill.isUsable()) continue;
			foreach (t in this.reachable(origin, skill.m.MaxRange))
			{
				if (skill.onVerifyTarget(origin, t)) { local d = this.nearestCompanyDistance(t); if (d < best) best = d; }
			}
		}
		return "nearest=" + this.nearestCompanyDistance(origin) + " bestFit=" + best + " usable=" + usable + " tiles=" + tiles + " fits=" + fits + " pool=" + _entity.getFlags().get("BVDemonMovePool");
	}

	// Probe (v0.9.27): is the engine calling this behaviour at all, and with what multiplier and list position?
	function evaluate( _entity )
	{
		local r = ::Time.getRound();
		local mult = "?";
		try { mult = this.getProperties().BehaviorMult[this.m.ID]; } catch (e) { mult = "err " + e; }
		if (!("EvalLog" in this.m) || this.m.EvalLog != r)
		{
			this.m.EvalLog <- r;
			::logInfo("[Demon Night][Move] evaluate() called: " + _entity.getName() + " round=" + r + " mult=" + mult + " id=" + this.m.ID);
		}
		return this.behavior.evaluate(_entity);
	}

	function onEvaluate( _entity )
	{
		this.m.Pick = null;
		if (this.hasMoveSkills(_entity) && !(("LastEval" in _entity.m) && _entity.m.LastEval == ::Time.getRound()))
		{
			_entity.m.rawset("LastEval", ::Time.getRound());
			::logInfo("[Demon Night][Move] eval " + _entity.getName() + " round=" + ::Time.getRound() + " hasSkills=" + ("MoveSkills" in _entity.m));
		}
		local p = this.pick(_entity);
		if (p == null && ("m" in _entity) && ("MoveSkills" in _entity.m))
		{
			local r = ::Time.getRound();
			if (!("LastNote" in _entity.m) || _entity.m.LastNote != r)
			{
				_entity.m.rawset("LastNote", r);
				::logInfo("[Demon Night][Move] none: " + _entity.getName() + " nearest=" + this.nearestCompanyDistance(_entity.getTile()) + " skills=" + _entity.m.MoveSkills.len());
			}
		}
		if (p == null) return this.Const.AI.Behavior.Score.Zero;
		this.m.Pick = p;
		return this.Const.AI.Behavior.Score.DemonNightMove;
	},

	function onExecute( _entity )
	{
		try
		{
			local p = this.m.Pick != null ? this.m.Pick : this.pick(_entity);
			this.m.Pick = null;
			if (p == null) return false;
			return p.Skill.onUse(_entity, p.Tile);
		}
		catch (e)
		{
			::logError("[Demon Night][AI] move failed: " + e);
			return false;
		}
	}
});
