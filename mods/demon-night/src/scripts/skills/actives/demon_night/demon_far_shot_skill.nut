// Demon Night: far shot (stage 3, first demon skill). Long-range attack, up to 12 tiles.
// Rules (TACTICS.md sections 4 and 9): the demon waits the first DemonRangedWaitRounds battle rounds so the
// company has to split; the hit pushes the struck unit one tile away (systems/knockback.nut, via the actor
// damage hook), which shows the direction of the shot. Structure follows the Battle Valkyries septium skill
// (scripts/skills/skill base, IsRanged, DirectDamageMult, damage set in onAnySkillUsed).
this.demon_far_shot_skill <- this.inherit("scripts/skills/skill", {
	m = {},

	function create()
	{
		this.m.ID = "bv_demon_night.active.far_shot";
		this.m.Name = "Далёкий выстрел";
		this.m.Description = "Демон бьёт по бойцу с расстояния до 12 клеток. Первые ходы боя ждёт, чтобы отряд разделился.";
		this.m.Type = this.Const.SkillType.Active;
		this.m.IsSerialized = false;
		this.m.IsActive = true;
		this.m.IsAttack = true;
		this.m.IsRanged = true;
		this.m.IsWeaponSkill = false;
		this.m.IsUsingHitchance = true;
		this.m.IsShieldRelevant = true;
		this.m.IsTargetingActor = true;
		this.m.IsShowingProjectile = false;
		this.m.DirectDamageMult = 0.2;
		this.m.ActionPointCost = 4;
		this.m.FatigueCost = 12;
		this.m.MinRange = 2;
		this.m.MaxRange = ::BVDemonNight.Config.DemonRangedMaxRange;
		this.m.MaxLevelDifference = 999;
	}

	// Damage of the shot. Ordinary demons: moderate, the company must still be able to survive it.
	function onAnySkillUsed(skill, target, p)
	{
		if (skill != this) return;
		p.DamageRegularMin = 14;
		p.DamageRegularMax = 22;
		p.DamageArmorMult = 1.0;
		p.RangedSkill = 70;
	}

	// Not before the wait is over: the first rounds are for the company to split.
	function isUsable()
	{
		local ok = this.skill.isUsable() && ::Time.getRound() > ::BVDemonNight.Config.DemonRangedWaitRounds;
		// Diagnostics: one line per demon per round, so the log shows whether the AI ever considers the shot.
		local user = this.getContainer() != null ? this.getContainer().getActor() : null;
		local key = user != null ? ("" + user.getID()) : "?";
		if (!("LastLog" in this.m) || this.m.LastLog != ::Time.getRound())
		{
			this.m.LastLog = ::Time.getRound();
			::logInfo("[Demon Night][Ranged] round=" + ::Time.getRound() + " user=" + key + " usable=" + ok);
		}
		return ok;
	}

	function onVerifyTarget(_originTile, _targetTile)
	{
		if (_targetTile == null || !_targetTile.IsOccupiedByActor) return false;
		local target = _targetTile.getEntity();
		local user = this.getContainer().getActor();
		if (target == null || user == null || user.isAlliedWith(target)) return false;
		local d = _originTile.getDistanceTo(_targetTile);
		return d >= this.m.MinRange && d <= this.m.MaxRange;
	}

	function onUse(_user, _targetTile)
	{
		if (!this.onVerifyTarget(_user.getTile(), _targetTile)) return false;
		local target = _targetTile.getEntity();
		::logInfo("[Demon Night][Far shot] " + _user.getName() + " -> " + target.getName() + " dist=" + _user.getTile().getDistanceTo(_targetTile));
		this.attackEntity(_user, target, false);
		return true;
	}
});
