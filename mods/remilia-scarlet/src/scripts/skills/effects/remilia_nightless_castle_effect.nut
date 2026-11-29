this.remilia_nightless_castle_effect <- this.inherit("scripts/skills/skill", {
	m = {
		TurnsLeft = 2,
		Penalty = 50
	},

	function create()
	{
		this.m.ID = "effects.remilia_nightless_castle";
		this.m.Name = "Nightless Castle";
		this.m.Icon = "skills/remilia_nightless_castle.png";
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
		return "Nightless Castle under Red Moon overwhelmed this target, causing its offense and defense to drop across the board.";
	}

	function getTooltip()
	{
		local neg = this.Const.UI.Color.NegativeValue;
		return [
			{ id = 1, type = "title", text = this.getName() },
			{ id = 2, type = "description", text = this.getDescription() },
			{ id = 3, type = "text", icon = "ui/icons/special.png", text = "Far and near skills and far and near defense [color=" + neg + "]-" + this.m.Penalty + "%[/color]" },
			{ id = 4, type = "text", icon = "ui/icons/special.png", text = "Remaining: [color=" + neg + "]" + this.m.TurnsLeft + "[/color] turns" }
		];
	}

	function onUpdate( _properties )
	{
		local mult = 1.0 - this.m.Penalty * 0.01;
		_properties.MeleeSkill *= mult;
		_properties.RangedSkill *= mult;
		_properties.MeleeDefense *= mult;
		_properties.RangedDefense *= mult;
	}

	function onTurnEnd()
	{
		if (--this.m.TurnsLeft <= 0) this.removeSelf();
	}

	function onCombatFinished()
	{
		this.removeSelf();
	}
});
