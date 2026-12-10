// Demon Night melee skill: Разрубающий Вихрь (Кадзэ-Дзан). Arc strike: hits the target and each other company unit
// next to the target (the arc). Uses the target's neighbours, so it is area damage for melee demons.
this.demon_melee_gale_skill <- this.inherit("scripts/skills/skill", {
	m = {},
	function create()
	{
		::BVDemonNight.OpaqueSkills.register(this.m.ID);
		this.m.ID = "bv_demon_night.attack.gale";
		this.m.Name = "Разрубающий Вихрь";
		this.m.Description = "Удар по дуге: поражает цель и соседнюю клетку рядом с ней.";
		this.m.Type = this.Const.SkillType.Active;
		this.m.IsSerialized = false;
		this.m.IsActive = true;
		this.m.IsAttack = true;
		this.m.IsWeaponSkill = false;
		this.m.IsUsingHitchance = true;
		this.m.IsShieldRelevant = true;
		this.m.IsTargetingActor = true;
		this.m.DirectDamageMult = 0.2;
		this.m.ActionPointCost = 5;
		this.m.FatigueCost = 14;
		this.m.MinRange = 1;
		this.m.MaxRange = 1;
	},
	function onAnySkillUsed( skill, target, p )
	{
		if (skill != this) return;
		p.DamageRegularMin = 10;
		p.DamageRegularMax = 16;
		p.DamageArmorMult = 0.8;
	},
	function onVerifyTarget( _originTile, _targetTile )
	{
		if (_targetTile == null || !_targetTile.IsOccupiedByActor) return false;
		local target = _targetTile.getEntity();
		local user = this.getContainer().getActor();
		if (target == null || user == null || user.isAlliedWith(target)) return false;
		return _originTile.getDistanceTo(_targetTile) == 1;
	},
	function onUse( _user, _targetTile )
	{
		if (!this.onVerifyTarget(_user.getTile(), _targetTile)) return false;
		local target = _targetTile.getEntity();
		::BVDemonNight.Fx.strike("gale", _targetTile);
		this.attackEntity(_user, target, false);
		// Arc: the other company units next to the target.
		for (local dir = 0; dir < 6; dir++)
		{
			if (!_targetTile.hasNextTile(dir)) continue;
			local t = _targetTile.getNextTile(dir);
			if (!t.IsOccupiedByActor || t.getEntity() == _user || t.getEntity() == target) continue;
			local other = t.getEntity();
			if (other.isAlliedWith(_user)) continue;
			if (_user.getTile().getDistanceTo(t) > 2) continue;
			::BVDemonNight.Fx.strike("gale", t);
			this.attackEntity(_user, other, false);
		}
		return true;
	}
});
