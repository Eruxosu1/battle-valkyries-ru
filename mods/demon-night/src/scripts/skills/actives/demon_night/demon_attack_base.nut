// Demon Night family attack base (TZ 7, stage 2). Pattern decides who is hit:
//   single  - one target;
//   twin    - two strikes on the same target;
//   whirl   - every enemy next to the user (area around the demon, the target only selects the direction);
//   pounce  - moves next to the target first (a free tile), then strikes; the move is part of the skill cost.
// Damage ranges and costs come from the family table (TZ 7); visual sequences are stage 4.
this.demon_attack_base <- this.inherit("scripts/skills/skill", {
	m = {
		Pattern = "single",
		Hits = 1,
		Reach = 2,
		DmgMin = 12,
		DmgMax = 18,
		Cost = 4,
		Fatigue = 10,
		MinRange = 1,
		MaxRange = 1
	},

	function create()
	{
		::BVDemonNight.OpaqueSkills.register(this.m.ID);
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
		// Party balance (systems/balance.nut): the damage follows the valkyries on the field. The stage multipliers
		// of the earlier placeholder are gone: stage II and III have their own numbers.
		local mult = 1.0;
		try { mult = ::BVDemonNight.Balance.factor(this.getContainer().getActor()); } catch (e) {}
		try { mult *= ::BVDemonNight.Passive.meleeMult(this.getContainer().getActor(), this); } catch (e) {}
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
		try { ::BVDemonNight.SkillAssets.popup(this.m.ID, _user); } catch (e) {}
		try { ::BVDemonNight.Anim.lunge(_user, _targetTile); } catch (e) {}
		try { ::BVDemonNight.SkillAssets.effect(this.m.ID, _targetTile); } catch (e) {}
		local target = _targetTile.getEntity();
		local pattern = this.m.Pattern;

		if (pattern == "pounce")
		{
			local land = this.landingTile(_user, _targetTile);
			if (land == null) return false;
			_user.setTile(land);
		}

		// Evolved patterns (stage III, TZ 4): a straight line from the user through the target (trajectory), or an area
		// around the target (zone). Every enemy found is struck once per hit.
		if (pattern == "line")
		{
			local dir = _user.getTile().getDirectionTo(_targetTile);
			local t = _user.getTile();
			local hit = 0;
			for (local k = 0; k < this.m.Reach; k++)
			{
				if (!t.hasNextTile(dir)) break;
				t = t.getNextTile(dir);
				if (!t.IsOccupiedByActor) continue;
				local e = t.getEntity();
				if (e == null || e.isAlliedWith(_user) || !e.isAlive()) continue;
				for (local h = 0; h < this.m.Hits; h++) { if (!e.isAlive()) break; this.attackEntity(_user, e); }
				hit++;
			}
			::logInfo("[Demon Night][Attack] " + this.getName() + " line hits " + hit);
			return true;
		}
		if (pattern == "zone")
		{
			local hit = 0;
			local tiles = [ _targetTile ];
			for (local dir = 0; dir < 6; dir++) { if (_targetTile.hasNextTile(dir)) tiles.push(_targetTile.getNextTile(dir)); }
			foreach (t in tiles)
			{
				if (!t.IsOccupiedByActor) continue;
				local e = t.getEntity();
				if (e == null || e.isAlliedWith(_user) || !e.isAlive()) continue;
				for (local h = 0; h < this.m.Hits; h++) { if (!e.isAlive()) break; this.attackEntity(_user, e); }
				hit++;
			}
			::logInfo("[Demon Night][Attack] " + this.getName() + " zone hits " + hit);
			return true;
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
				this.attackEntity(_user, e);
				hit++;
			}
			::logInfo("[Demon Night][Attack] " + this.getName() + " whirl hits " + hit);
			return true;
		}

		for (local h = 0; h < this.m.Hits; h++)
		{
			if (target == null || !target.isAlive()) break;
			this.attackEntity(_user, target);
		}
		return true;
	}
});
