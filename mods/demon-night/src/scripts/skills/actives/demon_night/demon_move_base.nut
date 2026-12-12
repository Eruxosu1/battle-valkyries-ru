// Demon Night movement skill base (TACTICS section 19). A movement skill moves the demon to a free tile.
// Modes: "line" (straight line, every tile on the way passable), "free" (any free tile in range; obstacles
// allowed), "adjacent_enemy" (the destination must touch a company unit). setTile does NOT check occupancy,
// so every skill checks IsEmpty; action points are spent by the skill (setTile does not charge them).
this.demon_move_base <- this.inherit("scripts/skills/skill", {
	m = {
		LastRound = -10,
		UsedThisBattle = false,
		Mode = "free",
		MinRange = 1,
		MaxRange = 4,
		Cooldown = 2,
		Once = false,
		Cost = 3
	},

	function create()
	{
		::BVDemonNight.OpaqueSkills.register(this.m.ID);
		try { this.m.Icon = ::BVDemonNight.SkillAssets.iconOf(this.m.ID); this.m.IconDisabled = ::BVDemonNight.SkillAssets.iconDisabledOf(this.m.ID); } catch (e) {}
		this.m.Type = this.Const.SkillType.Active;
		this.m.IsSerialized = false;
		this.m.IsActive = true;
		this.m.IsAttack = false;
		this.m.IsTargeted = true;
		this.m.ActionPointCost = this.m.Cost;
		this.m.FatigueCost = 6;
		this.m.MinRange = this.m.MinRange;
		this.m.MaxRange = this.m.MaxRange;
	},

	// Separate movement pool (designer): demons spend action points on attacks and a separate movement pool on
	// movement skills. The pool refills every round to DemonMovePool.
	function movePool( _user )
	{
		local f = _user.getFlags();
		if (f.get("BVDemonMovePoolRound") != ::Time.getRound())
		{
			f.set("BVDemonMovePoolRound", ::Time.getRound());
			f.set("BVDemonMovePool", ::BVDemonNight.Config.DemonMovePool);
		}
		return f.get("BVDemonMovePool");
	}

	function spendMovePool( _user, _cost )
	{
		_user.getFlags().set("BVDemonMovePool", this.movePool(_user) - _cost);
	}

	function isUsable()
	{
		if (!this.skill.isUsable()) return false;
		// The movement pool must cover the cost: otherwise the pick chooses a move that onUse then refuses,
		// and the demon repeats the same pick every turn without moving (1384 picks, 1 move in the last log).
		try
		{
			if (this.movePool(this.getContainer().getActor()) < this.m.ActionPointCost) return false;
		}
		catch (e) {}
		if (this.m.Once && this.m.UsedThisBattle) return false;
		return ::Time.getRound() - this.m.LastRound >= this.m.Cooldown;
	},

	function touchesCompany( _tile )
	{
		foreach (u in ::Tactical.Entities.getInstancesOfFaction(::Const.Faction.Player))
		{
			if (u.getTile().getDistanceTo(_tile) == 1) return true;
		}
		return false;
	},

	function onVerifyTarget( _originTile, _targetTile )
	{
		if (_targetTile == null || !_targetTile.IsEmpty) return false;
		local dist = _originTile.getDistanceTo(_targetTile);
		if (dist < this.m.MinRange || dist > this.m.MaxRange) return false;
		if (this.m.Mode == "adjacent_enemy" && !this.touchesCompany(_targetTile)) return false;
		if (this.m.Mode == "line")
		{
			local dir = _originTile.getDirectionTo(_targetTile);
			local t = _originTile;
			for (local k = 0; k < dist; k++)
			{
				if (!t.hasNextTile(dir)) return false;
				t = t.getNextTile(dir);
			}
			if (t.ID != _targetTile.ID) return false;
		}
		return true;
	},

	function onUse( _user, _targetTile )
	{
		local origin = _user.getTile();
		if (!this.onVerifyTarget(origin, _targetTile)) return false;
		local ap = _user.getActionPoints();
		local pool = this.movePool(_user);
		if (pool < this.m.ActionPointCost) return false;
		this.spendMovePool(_user, this.m.ActionPointCost);
		::BVDemonNight.Fx.moveStart(this.m.ID, origin);
		try { ::BVDemonNight.SkillAssets.effect(this.m.ID, origin); } catch (e) {}
		_user.setTile(_targetTile);
		::BVDemonNight.Fx.moveEnd(this.m.ID, _targetTile);
		try { ::BVDemonNight.SkillAssets.effect(this.m.ID, _targetTile); } catch (e) {}
		this.m.LastRound = ::Time.getRound();
		if (this.m.Once) this.m.UsedThisBattle = true;
		::logInfo("[Demon Night][Move] " + _user.getName() + " " + this.getName() + " " + origin.Coords.X + "," + origin.Coords.Y + " -> " + _targetTile.Coords.X + "," + _targetTile.Coords.Y + " AP " + ap + " -> " + _user.getActionPoints());
		return true;
	}
});
