this.remilia_forever_scarlet_effect <- this.inherit("scripts/skills/skill", {
	m = {
		TurnsLeft = 2,
		Reduction = 0.10
	},

	function create()
	{
		this.m.ID = "effects.remilia_forever_scarlet";
		this.m.Name = "Heartbroken";
		this.m.Icon = "skills/remilia_forever_scarlet.png";
		this.m.IconMini = "";
		this.m.Overlay = "";
		this.m.Type = this.Const.SkillType.StatusEffect;
		this.m.IsActive = false;
		this.m.IsStacking = false;
		this.m.IsRemovedAfterBattle = true;
	}

	function setStats( _turns, _reduction )
	{
		this.m.TurnsLeft = _turns;
		this.m.Reduction = _reduction;
	}

	function getDescription()
	{
		return "The bright red moon protects her, reducing the damage she takes.";
	}

	function getTooltip()
	{
		return [
			{ id = 1, type = "title", text = this.getName() },
			{ id = 2, type = "description", text = this.getDescription() },
			{ id = 3, type = "text", icon = "ui/icons/regular_damage.png", text = "get hurt [color=" + this.Const.UI.Color.PositiveValue + "]-" + ::Math.floor(this.m.Reduction * 100 + 0.5) + "%[/color]" },
			{ id = 4, type = "text", icon = "ui/icons/special.png", text = "Remaining: [color=" + this.Const.UI.Color.NegativeValue + "]" + this.m.TurnsLeft + "[/color] turns" }
		];
	}

	function onUpdate( _properties )
	{
		_properties.DamageReceivedTotalMult *= (1.0 - this.m.Reduction);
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
