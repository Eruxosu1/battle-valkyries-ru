this.remilia_night_king_trait <- this.inherit("scripts/skills/traits/character_trait", {
	m = {},

	function create()
	{
		this.character_trait.create();
		this.m.ID = "trait.remilia_night_king";
		this.m.Name = "Night King";
		this.m.Icon = "skills/remilia_night_king.png";
		this.m.Description = "As night falls, the owner of Scarlet Devil Mansion takes back the power that belongs to the vampire. Gain moderate attack and defense, initiative and determination bonuses in night battles, and be immune to various abnormalities.";
		this.m.Order = this.Const.SkillOrder.Trait - 2;
		this.m.Excluded = [];
		this.m.Titles = [];
	}

	function isNightActive()
	{
		try
		{
			return this.getContainer().hasSkill("special.night");
		}
		catch (e) {}

		return false;
	}

	function getTooltip()
	{
		local active = this.isNightActive();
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
				icon = "ui/icons/vision.png",
				text = "Basic vision is at least [color=" + this.Const.UI.Color.PositiveValue + "]" + ::Remilia.Config.RemiliaBaseVision + "[/color], night extra [color=" + this.Const.UI.Color.PositiveValue + "]+" + ::Remilia.Config.RemiliaNightVisionBonus + "[/color]"
			},
			{
				id = 11,
				type = "text",
				icon = "ui/icons/special.png",
				text = "[color=" + this.Const.UI.Color.PositiveValue + "] At night [/color], melee attack, ranged attack, and melee defense are increased by 10%, initiative value is increased by 10%, long-range defense is increased by 25%, determination is increased by 10%, and +3 long-range range hit correction is obtained."
			},
			{
				id = 12,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Immune to poisoning/Bleeding/fire/displacement/stun/entangle/mental attack/new injury/morale effect at night."
			}
		];

		if (!active)
		{
			ret.push({
				id = 13,
				type = "text",
				icon = "ui/tooltips/warning.png",
				text = "It is not currently night, and the combat bonus of Night King has not yet taken effect."
			});
		}

		return ret;
	}

	function onUpdate( _properties )
	{
		if (_properties.Vision < ::Remilia.Config.RemiliaBaseVision)
		{
			_properties.Vision = ::Remilia.Config.RemiliaBaseVision;
		}

		if (!this.isNightActive())
		{
			this.m.Type = this.Const.SkillType.Trait;
			return;
		}

		this.m.Type = this.Const.SkillType.Trait | this.Const.SkillType.StatusEffect;
		_properties.Initiative *= 1.10;
		_properties.RangedSkill *= 1.10;
		_properties.HitChanceAdditionalWithEachTile += 3;
		_properties.MeleeSkill *= 1.10;
		_properties.MeleeDefense *= 1.10;
		_properties.RangedDefense *= 1.25;
		_properties.Bravery *= 1.10;
		_properties.Vision += ::Remilia.Config.RemiliaNightVisionBonus;

		_properties.IsImmuneToPoison = true;
		_properties.IsImmuneToBleeding = true;
		_properties.IsImmuneToFire = true;
		_properties.IsImmuneToKnockBackAndGrab = true;
		_properties.IsImmuneToStun = true;
		_properties.IsImmuneToRoot = true;
		_properties.MoraleCheckBraveryMult[this.Const.MoraleCheckType.MentalAttack] *= 1000.0;
		_properties.IsAffectedByFreshInjuries = false;
		_properties.IsAffectedByLosingHitpoints = false;
	}
});
