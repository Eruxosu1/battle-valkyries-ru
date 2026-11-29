// 超凡存在: carried by every Kindred of Remilia's line (granted alongside the Remilia trait in
// makeRemilia). Unconditional bonuses for EVERY carrier - attack skill, stamina recovery, damage
// and initiative - the mark of a being that has stepped past mortal limits. No First-Kindred-only
// clause anymore; the tooltip is just the plain buff list.
this.remilia_rosenberg_family_trait <- this.inherit("scripts/skills/traits/character_trait", {
	m = {},

	function create()
	{
		this.character_trait.create();
		this.m.ID = "trait.remilia_rosenberg_family";
		this.m.Name = "extraordinary existence";
		this.m.Icon = "ui/traits/trait_icon_63.png";   // vanilla trait frame (gold border), kept on purpose
		this.m.Description = "The trajectory of fate was arbitrarily manipulated at the vampire lord's fingertips. With her absolute majesty, she turned the surroundings into an endless bloody carnival, making all mortal resistance futile.";
		this.m.Excluded = [];
	}

	function onUpdate( _properties )
	{
		try
		{
			_properties.MeleeSkill += 5;
			_properties.RangedSkill += 5;
			_properties.FatigueRecoveryRate += 3;
			_properties.Initiative += 5;
			_properties.DamageTotalMult *= 1.05;
			_properties.XPGainMult *= 1.05;   // 聪慧的经验增益，已并入本特质
		}
		catch (e) {}
	}

	function getTooltip()
	{
		local ret = this.character_trait.getTooltip();

		try
		{
			ret.push({ id = 90, type = "text", icon = "ui/icons/melee_skill.png",
				text = "Melee and ranged skills [color=" + this.Const.UI.Color.PositiveValue + "]+5[/color]" });
			ret.push({ id = 91, type = "text", icon = "ui/icons/fatigue.png",
				text = "Extra Recovery per Turn [color=" + this.Const.UI.Color.PositiveValue + "]+3[/color] fatigue value" });
			ret.push({ id = 92, type = "text", icon = "ui/icons/regular_damage.png",
				text = "Damage [color=" + this.Const.UI.Color.PositiveValue + "]+5%[/color]" });
			ret.push({ id = 93, type = "text", icon = "ui/icons/initiative.png",
				text = "Initiative [color=" + this.Const.UI.Color.PositiveValue + "]+5[/color]" });
			ret.push({ id = 94, type = "text", icon = "ui/icons/special.png",
				text = "Experience gained [color=" + this.Const.UI.Color.PositiveValue + "]+5%[/color] (fused from \"wisdom\")" });
		}
		catch (e) {}

		return ret;
	}
});
