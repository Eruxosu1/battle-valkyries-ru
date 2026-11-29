this.remilia_blood_majesty_effect <- this.inherit("scripts/skills/skill", {
	m = {
		TurnsLeft = 1,
		Penalty = 20
	},

	function create()
	{
		this.m.ID = "effects.remilia_blood_majesty";
		this.m.Name = "Majesty";
		this.m.Icon = "skills/remilia_night_king.png";
		this.m.IconMini = "";
		this.m.Overlay = "";
		this.m.Type = this.Const.SkillType.StatusEffect;
		this.m.IsActive = false;
		this.m.IsStacking = false;
		this.m.IsRemovedAfterBattle = true;
	}

	function setStats( _turns, _penalty )
	{
		this.m.TurnsLeft = _turns;
		this.m.Penalty = _penalty;
	}

	function getDescription()
	{
		return "Suppressed by Mistress of the Scarlet Devil Mansion's Majesty, melee attack and melee defense decrease; they recover when leaving her side.";
	}

	function getTooltip()
	{
		local neg = this.Const.UI.Color.NegativeValue;
		return [
			{ id = 1, type = "title", text = this.getName() },
			{ id = 2, type = "description", text = this.getDescription() },
			{ id = 3, type = "text", icon = "ui/icons/melee_skill.png", text = "Melee skills [color=" + neg + "]-" + this.m.Penalty + "%[/color]" },
			{ id = 4, type = "text", icon = "ui/icons/melee_defense.png", text = "Melee Defense [color=" + neg + "]-" + this.m.Penalty + "%[/color]" }
		];
	}

	function onUpdate( _properties )
	{
		local mult = 1.0 - this.m.Penalty * 0.01;
		_properties.MeleeSkill *= mult;
		_properties.MeleeDefense *= mult;
	}

	// 1-turn duration, refreshed each Remilia turn while the enemy stays adjacent; once it walks
	// out of her aura the debuff lapses (no longer refreshed) - i.e. only adjacent enemies suffer it.
	function onTurnEnd()
	{
		if (--this.m.TurnsLeft <= 0) this.removeSelf();
	}

	function onCombatFinished()
	{
		this.removeSelf();
	}
});
