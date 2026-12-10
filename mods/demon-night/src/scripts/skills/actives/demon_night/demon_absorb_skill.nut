// Demon Night absorption (TZ 5, evolution). The demon steps onto the tile of a dead fighter and eats it.
// One corpse gives one absorption: the corpse is consumed, so the same corpse cannot be eaten twice. To absorb
// three fighters the demon must eat three corpses on three different tiles. Corpses are not digested (no effects).
// Eating happens as part of the skill: the demon moves onto the tile (setTile does not check occupancy, so the
// tile must be empty) and the corpse is removed from the tile's Properties.
// Action point cost is a placeholder until balance.
this.demon_absorb_skill <- this.inherit("scripts/skills/skill", {
	m = {
		Cost = 4
	},

	function create()
	{
		::BVDemonNight.OpaqueSkills.register(this.m.ID);
		this.m.ID = "bv_demon_night.absorb.corpse";
		this.m.Name = "Поглощение";
		this.m.Description = "Встать на клетку мёртвого бойца и съесть его тело. Один труп — одно поглощение.";
		this.m.Type = this.Const.SkillType.Active;
		this.m.IsSerialized = false;
		this.m.IsActive = true;
		this.m.IsAttack = false;
		this.m.IsTargeted = true;
		this.m.ActionPointCost = this.m.Cost;
		this.m.FatigueCost = 6;
		this.m.MinRange = 1;
		this.m.MaxRange = 1;
	},

	function corpseAt( _tile )
	{
		try { return _tile != null && _tile.Properties.has("Corpse"); } catch (e) { return false; }
	},

	function onVerifyTarget( _originTile, _targetTile )
	{
		// Only awakened demons can feed (awakened = stage II, TZ 5).
		local u = this.getContainer().getActor();
		if (u == null || u.getFlags().get("BVDemonAwakened") != true) return false;
		if (_targetTile == null || !_targetTile.IsEmpty) return false;
		if (!this.corpseAt(_targetTile)) return false;
		local d = _originTile.getDistanceTo(_targetTile);
		return d >= this.m.MinRange && d <= this.m.MaxRange;
	},

	function onUse( _user, _targetTile )
	{
		if (!this.onVerifyTarget(_user.getTile(), _targetTile)) return false;
		local ap = _user.getActionPoints();
		if (ap < this.m.ActionPointCost) return false;
		_user.setActionPoints(ap - this.m.ActionPointCost);
		_user.setTile(_targetTile);
		_targetTile.Properties.remove("Corpse");
		local f = _user.getFlags();
		f.set("BVAbsorbs", ::BVDemonNight.Num(_user, "BVAbsorbs") + 1);
		::logInfo("[Demon Night][Absorb] " + _user.getName() + " eats a corpse at " + _targetTile.Coords.X + "," + _targetTile.Coords.Y + " (absorbs " + ::BVDemonNight.Num(_user, "BVAbsorbs") + ")");
		return true;
	}
});
