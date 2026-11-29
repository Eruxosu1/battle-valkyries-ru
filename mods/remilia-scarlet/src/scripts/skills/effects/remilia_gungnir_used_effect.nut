this.remilia_gungnir_used_effect <- this.inherit("scripts/skills/skill", {
	m = {},

	function create()
	{
		this.m.ID = "effects.remilia_gungnir_used";
		this.m.Name = "Gungnir is used";
		this.m.Icon = "skills/remilia_gungnir.png";
		this.m.Type = this.Const.SkillType.StatusEffect;
		this.m.IsActive = false;
		this.m.IsHidden = true;
		this.m.IsStacking = false;
		this.m.IsRemovedAfterBattle = true;
	}

	function onCombatFinished()
	{
		this.removeSelf();
	}
});
