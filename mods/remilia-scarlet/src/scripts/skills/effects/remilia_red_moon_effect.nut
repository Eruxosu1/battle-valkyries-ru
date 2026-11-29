this.remilia_red_moon_effect <- this.inherit("scripts/skills/skill", {
	m = {},

	function create()
	{
		this.m.ID = "effects.remilia_red_moon";
		this.m.Name = "Red Moon Form";
		this.m.Icon = "skills/remilia_red_moon_arrival.png";
		this.m.IconMini = "";
		this.m.Overlay = "";
		this.m.Type = this.Const.SkillType.StatusEffect;
		this.m.IsActive = false;
		this.m.IsStacking = false;
		this.m.IsRemovedAfterBattle = true;
	}

	function getDescription()
	{
		return "Red Moon has risen.";
	}

	function getTooltip()
	{
		local actor = this.getContainer().getActor();
		local active = ::Remilia.isGraceActive(actor);
		local ret = [
			{ id = 1, type = "title", text = this.getName() },
			{ id = 2, type = "description", text = this.getDescription() },
			{ id = 3, type = "text", icon = "ui/icons/melee_skill.png", text = "Additional melee skills [color=" + this.Const.UI.Color.PositiveValue + "]+" + ::Remilia.Config.RedMoonStatBonus + "[/color]" },
			{ id = 4, type = "text", icon = "ui/icons/ranged_skill.png", text = "Additional ranged skills [color=" + this.Const.UI.Color.PositiveValue + "]+" + ::Remilia.Config.RedMoonStatBonus + "[/color]" },
			{ id = 5, type = "text", icon = "ui/icons/melee_defense.png", text = "Extra melee defense [color=" + this.Const.UI.Color.PositiveValue + "]+" + ::Remilia.Config.RedMoonStatBonus + "[/color]" },
			{ id = 6, type = "text", icon = "ui/icons/ranged_defense.png", text = "Additional remote defense [color=" + this.Const.UI.Color.PositiveValue + "]+" + ::Remilia.Config.RedMoonStatBonus + "[/color]" },
			{ id = 7, type = "text", icon = "ui/icons/action_points.png", text = "The upper limit of action points is fixed at least [color=" + this.Const.UI.Color.PositiveValue + "]" + ::Remilia.Config.RedMoonActionPoints + "[/color]" },
			{ id = 8, type = "text", icon = "ui/icons/initiative.png", text = "Initiative [color=" + this.Const.UI.Color.PositiveValue + "]+" + ::Remilia.Config.RedMoonInitiativeBonus + "[/color]" },
			{ id = 9, type = "text", icon = "ui/icons/regular_damage.png", text = "RemiliaBlood Artdamage [color=" + this.Const.UI.Color.PositiveValue + "]+" + ::Remilia.pct(::Remilia.Config.RedMoonArtDamageMult) + "%[/color]" }
		];

		if (!active)
		{
			ret.push({ id = 10, type = "text", icon = "ui/tooltips/warning.png", text = "Grace of the Night King is not effective: the maximum armor value of the equipment is not 0. This form only displays the stage and does not provide passive and stage Blood Art damage increase." });
		}

		return ret;
	}

	function onUpdate( _properties )
	{
		if (!::Remilia.isGraceActive(this.getContainer().getActor()))
		{
			return;
		}

		_properties.MeleeSkill += ::Remilia.Config.RedMoonStatBonus;
		_properties.RangedSkill += ::Remilia.Config.RedMoonStatBonus;
		_properties.MeleeDefense += ::Remilia.Config.RedMoonStatBonus;
		_properties.RangedDefense += ::Remilia.Config.RedMoonStatBonus;
		_properties.Initiative += ::Remilia.Config.RedMoonInitiativeBonus;
		if (_properties.ActionPoints < ::Remilia.Config.RedMoonActionPoints)
		{
			_properties.ActionPoints = ::Remilia.Config.RedMoonActionPoints;
		}
	}
});
