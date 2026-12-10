// Demon Night melee skill: Коготь Рассекающий Луну (Цумэ-Гэцу). Two quick strikes on one target, no effects.
// Simplified: one attack with a higher damage range (the second strike is not modelled yet).
this.demon_melee_claw_skill <- this.inherit("scripts/skills/skill", {
	m = {},
	function create()
	{
		::BVDemonNight.OpaqueSkills.register(this.m.ID);
		this.m.ID = "bv_demon_night.attack.claw";
		this.m.Name = "Коготь Рассекающий Луну";
		this.m.Description = "Два быстрых удара когтями по одной цели.";
		this.m.Type = this.Const.SkillType.Active;
		this.m.IsSerialized = false;
		this.m.IsActive = true;
		this.m.IsAttack = true;
		this.m.IsWeaponSkill = false;
		this.m.IsUsingHitchance = true;
		this.m.IsShieldRelevant = true;
		this.m.IsTargetingActor = true;
		this.m.DirectDamageMult = 0.2;
		this.m.ActionPointCost = 4;
		this.m.FatigueCost = 10;
		this.m.MinRange = 1;
		this.m.MaxRange = 1;
	},
	function onAnySkillUsed( skill, target, p )
	{
		if (skill != this) return;
		p.DamageRegularMin = 16;
		p.DamageRegularMax = 24;
		p.DamageArmorMult = 1.0;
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
		::BVDemonNight.Fx.strike("claw", _targetTile);
		this.attackEntity(_user, _targetTile.getEntity(), false);
		return true;
	}
});
