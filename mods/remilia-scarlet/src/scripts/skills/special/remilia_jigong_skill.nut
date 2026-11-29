this.remilia_jigong_skill <- this.inherit("scripts/skills/skill", {
	m = {},

	function create()
	{
		this.m.ID = "special.remilia_jigong_skill";
		this.m.Name = "Grace of the Night King";
		this.m.Icon = "skills/remilia_grace.png";
		this.m.Description = "Night King will not hide the moonlight in an iron shell. When not equipped with any armor, Remilia's three-stage form is completely released.";
		this.m.Type = this.Const.SkillType.StatusEffect;
		this.m.Order = this.Const.SkillOrder.First;
		this.m.IsActive = false;
		this.m.IsStacking = false;
		this.m.IsSerialized = true;
		this.m.IsHidden = false;
	}

	function getTooltip()
	{
		local actor = this.getContainer().getActor();
		local armorMax = ::Remilia.getEquippedArmorMax(actor);
		local active = ::Remilia.isGraceActive(actor);
		local bonusDamage = ::Remilia.getGraceInitiativeDamageBonus(actor);
		local color = active ? this.Const.UI.Color.PositiveValue : this.Const.UI.Color.NegativeValue;

		local ret = [
			{
				id = 1,
				type = "title",
				text = this.getName()
			},
			{
				id = 2,
				type = "description",
				text = this.getDescription()
			},
			{
				id = 10,
				type = "text",
				icon = "ui/icons/armor_body.png",
				text = "The current total maximum armor value of the head and body: [color=" + color + "]" + armorMax + "[/color]"
			}
		];

		if (active)
		{
			ret.push({
				id = 11,
				type = "text",
				icon = "ui/icons/health.png",
				text = "Maximum health value [color=" + this.Const.UI.Color.PositiveValue + "] (Basic +" + ::Remilia.Config.RemiliaGraceHitpointsFlat + "）×" + ::Remilia.Config.RemiliaGraceHitpointsMult + "[/color]"
			});
			ret.push({
				id = 12,
				type = "text",
				icon = "ui/icons/regular_damage.png",
				text = "New Moon/Red Moon phase passive and Blood Art damage increase take effect."
			});
			ret.push({
				id = 13,
				type = "text",
				icon = "ui/icons/initiative.png",
				text = "The active value is converted into Blood Art damage: [color=" + this.Const.UI.Color.PositiveValue + "]+" + bonusDamage + "[/color] points"
			});
		}
		else
		{
			ret.push({
				id = 11,
				type = "text",
				icon = "ui/tooltips/warning.png",
				text = "The total maximum armor value required for the head and body is [color=" + this.Const.UI.Color.PositiveValue + "]0[/color]; The current passive and stage Blood Art damage increase is not effective."
			});
		}

		return ret;
	}

	function onUpdate( _properties )
	{
		local actor = this.getContainer().getActor();
		if (!::Remilia.isGraceActive(actor))
		{
			return;
		}

		_properties.HitpointsMult *= ::Remilia.Config.RemiliaGraceHitpointsMult;
		_properties.Hitpoints += ::Remilia.Config.RemiliaGraceHitpointsFlat;
	}
});
