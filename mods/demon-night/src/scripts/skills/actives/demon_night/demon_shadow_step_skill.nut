// Demon Night movement skill (TACTICS section 19): Shadow Step. A demon moves in a straight line 2-4 tiles.
// It never walks: this is the only way a demon changes tile. Rules checked here, before any move:
// the target tile is free (setTile does NOT check occupancy), the path is straight, the demon has the action
// points, and the skill is off cooldown (2 rounds). Action points are spent by the skill (setTile does not charge).
this.demon_shadow_step_skill <- this.inherit("scripts/skills/skill", {
	m = {
		LastRound = -10
	},

	function create()
	{
		this.m.ID = "bv_demon_night.move.shadow_step";
		this.m.Name = "Теневой Шаг";
		this.m.Description = "Демон скользит по прямой на 2-4 клетки. Стоит очки действия. Перезарядка 2 хода.";
		this.m.Type = this.Const.SkillType.Active;
		this.m.IsSerialized = false;
		this.m.IsActive = true;
		this.m.IsAttack = false;
		this.m.IsTargeted = true;
		this.m.ActionPointCost = 3;
		this.m.FatigueCost = 8;
		this.m.MinRange = 2;
		this.m.MaxRange = 4;
	},

	function isUsable()
	{
		if (!this.skill.isUsable()) return false;
		return ::Time.getRound() - this.m.LastRound >= 2;
	},

	// Straight line from the user to the target, 2..MaxRange tiles, every tile on the way passable.
	function onVerifyTarget( _originTile, _targetTile )
	{
		if (_targetTile == null || !_targetTile.IsEmpty) return false;
		local dist = _originTile.getDistanceTo(_targetTile);
		if (dist < this.m.MinRange || dist > this.m.MaxRange) return false;
		local dir = _originTile.getDirectionTo(_targetTile);
		local t = _originTile;
		for (local k = 0; k < dist; k++)
		{
			if (!t.hasNextTile(dir)) return false;
			t = t.getNextTile(dir);
		}
		return t.ID == _targetTile.ID;
	},

	function onUse( _user, _targetTile )
	{
		local origin = _user.getTile();
		if (!this.onVerifyTarget(origin, _targetTile)) return false;
		local ap = _user.getActionPoints();
		if (ap < this.m.ActionPointCost) return false;
		_user.setActionPoints(ap - this.m.ActionPointCost);
		_user.setTile(_targetTile);
		this.m.LastRound = ::Time.getRound();
		::logInfo("[Demon Night][Move] " + _user.getName() + " shadow step " + origin.Coords.X + "," + origin.Coords.Y + " -> " + _targetTile.Coords.X + "," + _targetTile.Coords.Y + " AP " + ap + " -> " + _user.getActionPoints());
		return true;
	}
});
