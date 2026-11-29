this.remilia_blood_mark_effect <- this.inherit("scripts/skills/skill", {
	m = {
		TurnsLeft = 3
	},

	function create()
	{
		this.m.ID = "effects.remilia_blood_mark";
		this.m.Name = "Blood Mark";
		this.m.Icon = "skills/remilia_blood_mark.png";
		this.m.IconMini = "";
		this.m.Overlay = "";
		this.m.Type = this.Const.SkillType.StatusEffect;
		this.m.IsActive = false;
		this.m.IsStacking = false;
		this.m.IsRemovedAfterBattle = true;
	}

	function setTurns( _turns )
	{
		this.m.TurnsLeft = _turns;
	}

	function getDescription()
	{
		return "This target is marked with blood. RemiliaThe damage dealt ignores armor.";
	}

	function getTooltip()
	{
		return [
			{ id = 1, type = "title", text = this.getName() },
			{ id = 2, type = "description", text = this.getDescription() },
			{ id = 3, type = "text", icon = "ui/icons/special.png", text = "Remaining: [color=" + this.Const.UI.Color.NegativeValue + "]" + this.m.TurnsLeft + "[/color] turns" }
		];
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
