// Demon Night melee skill: Пожирающий Укус (Кодзи-Кайсэн). A bite that feeds the demon: after the bite it heals
// a share of its own hit points. Approximate: a fixed heal per use (the damage dealt is not read here yet).
this.demon_melee_feed_skill <- this.inherit("scripts/skills/skill", {
	m = {},
	function create()
	{
		::BVDemonNight.OpaqueSkills.register(this.m.ID);
		this.m.ID = "bv_demon_night.attack.feed";
		this.m.Name = "Пожирающий Укус";
		this.m.Description = "Укус, который восстанавливает демону часть здоровья.";
		this.m.Type = this.Const.SkillType.Active;
		this.m.IsSerialized = false;
		this.m.IsActive = true;
		this.m.IsAttack = true;
		this.m.IsWeaponSkill = false;
		this.m.IsUsingHitchance = true;
		this.m.IsShieldRelevant = false;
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
		p.DamageRegularMin = 12;
		p.DamageRegularMax = 18;
		p.DamageArmorMult = 0.6;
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
		::BVDemonNight.Fx.strike("feed", _targetTile);
		this.attackEntity(_user, _targetTile.getEntity(), false);
		local hp = _user.getHitpoints();
		local max = _user.getHitpointsMax();
		local heal = this.Math.min(8, max - hp);
		if (heal > 0) _user.setHitpoints(hp + heal);
		::logInfo("[Demon Night][Feed] " + _user.getName() + " heals " + heal);
		return true;
	}
});
