this.remilia_new_moon_effect <- this.inherit("scripts/skills/skill", {
	m = {},

	function create()
	{
		this.m.ID = "effects.remilia_new_moon";
		this.m.Name = "New Moon Form";
		this.m.Icon = "skills/remilia_blood_river.png";
		this.m.IconMini = "";
		this.m.Overlay = "";
		this.m.Type = this.Const.SkillType.StatusEffect;
		this.m.IsActive = false;
		this.m.IsStacking = false;
		this.m.IsRemovedAfterBattle = true;
	}

	function getDescription()
	{
		return "New Moon rose, and the eldest lady finally started the game seriously.";
	}

	function getTooltip()
	{
		local actor = this.getContainer().getActor();
		local active = ::Remilia.isGraceActive(actor);
		local ret = [
			{ id = 1, type = "title", text = this.getName() },
			{ id = 2, type = "description", text = this.getDescription() },
			{ id = 3, type = "text", icon = "ui/icons/melee_skill.png", text = "Melee skills [color=" + this.Const.UI.Color.PositiveValue + "]+" + ::Remilia.Config.NewMoonStatBonus + "[/color]" },
			{ id = 4, type = "text", icon = "ui/icons/ranged_skill.png", text = "Remote skills [color=" + this.Const.UI.Color.PositiveValue + "]+" + ::Remilia.Config.NewMoonStatBonus + "[/color]" },
			{ id = 5, type = "text", icon = "ui/icons/melee_defense.png", text = "Melee Defense [color=" + this.Const.UI.Color.PositiveValue + "]+" + ::Remilia.Config.NewMoonStatBonus + "[/color]" },
			{ id = 6, type = "text", icon = "ui/icons/ranged_defense.png", text = "Remote defense [color=" + this.Const.UI.Color.PositiveValue + "]+" + ::Remilia.Config.NewMoonStatBonus + "[/color]" },
			{ id = 65, type = "text", icon = "ui/icons/action_points.png", text = "The upper limit of action points is fixed at least [color=" + this.Const.UI.Color.PositiveValue + "]" + ::Remilia.Config.NewMoonActionPoints + "[/color]" },
			{ id = 7, type = "text", icon = "ui/icons/regular_damage.png", text = "RemiliaBlood Artdamage [color=" + this.Const.UI.Color.PositiveValue + "]+" + ::Remilia.pct(::Remilia.Config.NewMoonArtDamageMult) + "%[/color]" }
		];

		if (!active)
		{
			ret.push({ id = 8, type = "text", icon = "ui/tooltips/warning.png", text = "Grace of the Night King is not effective: the maximum armor value of the equipment is not 0. This form only displays the stage and does not provide passive and stage Blood Art damage increase." });
		}

		return ret;
	}

	function onUpdate( _properties )
	{
		if (!::Remilia.isGraceActive(this.getContainer().getActor()))
		{
			return;
		}

		_properties.MeleeSkill += ::Remilia.Config.NewMoonStatBonus;
		_properties.RangedSkill += ::Remilia.Config.NewMoonStatBonus;
		_properties.MeleeDefense += ::Remilia.Config.NewMoonStatBonus;
		_properties.RangedDefense += ::Remilia.Config.NewMoonStatBonus;
		if (_properties.ActionPoints < ::Remilia.Config.NewMoonActionPoints)
		{
			_properties.ActionPoints = ::Remilia.Config.NewMoonActionPoints;
		}
	}
});
