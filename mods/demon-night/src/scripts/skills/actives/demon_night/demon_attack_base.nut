// Demon Night family attack base (TZ 7, stage 2). Pattern decides who is hit:
//   single  - one target;
//   twin    - two strikes on the same target;
//   whirl   - every enemy next to the user (area around the demon, the target only selects the direction);
//   pounce  - moves next to the target first (a free tile), then strikes; the move is part of the skill cost.
// Damage ranges and costs come from the family table (TZ 7); visual sequences are stage 4.
this.demon_attack_base <- this.inherit("scripts/skills/skill", {
	m = {
		Pattern = "single",
		DmgMin = 12,
		DmgMax = 18,
		Cost = 4,
		Fatigue = 10,
		MinRange = 1,
		MaxRange = 1
	},

	function create()
	{
		this.m.Type = this.Const.SkillType.Active;
		this.m.IsSerialized = false;
		this.m.IsActive = true;
		this.m.IsAttack = true;
		this.m.IsWeaponSkill = false;
		this.m.IsUsingHitchance = true;
		this.m.IsShieldRelevant = true;
		this.m.IsTargetingActor = true;
		this.m.DirectDamageMult = 0.2;
		this.m.ActionPointCost = this.m.Cost;
		this.m.FatigueCost = this.m.Fatigue;
		this.m.MinRange = this.m.MinRange;
		this.m.MaxRange = this.m.MaxRange;
	},

	function onAnySkillUsed( skill, target, p )
	{
		if (skill != this) return;
		// Stage multiplier (placeholder until stage II/III versions exist): I x1.0, II x1.25, III x1.5.
		local mult = 1.0;
		try
		{
			local st = this.getContainer().getActor().m.Profile.Stage;
			if (st == "II") mult = 1.25;
			if (st == "III") mult = 1.5;
		}
		catch (e) {}
		p.DamageRegularMin = this.m.DmgMin * mult;
		p.DamageRegularMax = this.m.DmgMax * mult;
		p.DamageArmorMult = 1.0;
	},

	function onVerifyTarget( _originTile, _targetTile )
	{
		if (_targetTile == null || !_targetTile.IsOccupiedByActor) return false;
		local target = _targetTile.getEntity();
		local user = this.getContainer().getActor();
		if (target == null || user == null || user.isAlliedWith(target)) return false;
		local d = _originTile.getDistanceTo(_targetTile);
		return d >= this.m.MinRange && d <= this.m.MaxRange;
	},

	// A free tile next to the target, nearest to the user (pounce).
	function landingTile( _user, _targetTile )
	{
		local best = null;
		local bestD = 999;
		for (local dir = 0; dir < 6; dir++)
		{
			if (!_targetTile.hasNextTile(dir)) continue;
			local t = _targetTile.getNextTile(dir);
			if (!t.IsEmpty) continue;
			local d = _user.getTile().getDistanceTo(t);
			if (d < bestD) { bestD = d; best = t; }
		}
		return best;
	},

	function onUse( _user, _targetTile )
	{
		if (!this.onVerifyTarget(_user.getTile(), _targetTile)) return false;
		local target = _targetTile.getEntity();
		local pattern = this.m.Pattern;

		if (pattern == "pounce")
		{
			local land = this.landingTile(_user, _targetTile);
			if (land == null) return false;
			_user.setTile(land);
		}

		if (pattern == "whirl")
		{
			local hit = 0;
			for (local dir = 0; dir < 6; dir++)
			{
				if (!_user.getTile().hasNextTile(dir)) continue;
				local t = _user.getTile().getNextTile(dir);
				if (!t.IsOccupiedByActor) continue;
				local e = t.getEntity();
				if (e == null || e.isAlliedWith(_user)) continue;
				this.attackEntity(_user, e, false);
				hit++;
			}
			::logInfo("[Demon Night][Attack] " + this.getName() + " whirl hits " + hit);
			return true;
		}

		this.attackEntity(_user, target, false);
		if (pattern == "twin" && target != null && target.isAlive())
		{
			this.attackEntity(_user, target, false);
		}
		return true;
	}
});
