// Responsibility: granted to every Kindred (they may sire, so they may bear it). Dormant with no
// burden; when a descendant of this Kindred is Starving/Frenzied or recently died in that state,
// it applies a flat penalty to all attributes plus a combat penalty (less damage dealt, more
// taken). All the burden math lives in remilia/responsibility.nut.
this.remilia_responsibility_trait <- this.inherit("scripts/skills/traits/character_trait", {
	m = {},

	function create()
	{
		this.character_trait.create();
		this.m.ID = "trait.remilia_responsibility";
		this.m.Name = "Bloodline Burden";
		this.m.Icon = "ui/traits/trait_icon_63.png";   // placeholder - swap for custom art later
		this.m.Description = "The blood of those you transform is also your burden. When the Kindred in your bloodline becomes thirsty, goes into a blood frenzy, or dies in that state, the weight weighs on you until you take care of your bloodline.";
		this.m.Excluded = [];
	}

	function onUpdate( _properties )
	{
		try
		{
			local actor = this.getContainer().getActor();
			if (actor == null || !("getResponsibilityBurden" in ::Remilia)) return;

			local burden = ::Remilia.getResponsibilityBurden(actor);
			if (burden <= 0) return;

			local flat = ::Math.floor(burden + 0.5);

			_properties.Hitpoints     -= flat;
			_properties.Stamina       -= flat;
			_properties.Initiative    -= flat;
			_properties.Bravery       -= flat;
			_properties.MeleeSkill    -= flat;
			_properties.RangedSkill   -= flat;
			_properties.MeleeDefense  -= flat;
			_properties.RangedDefense -= flat;

			local dmgPer = burden * ::Remilia.Config.ResponsibilityDamagePer;
			_properties.DamageTotalMult *= (1.0 - dmgPer);
			_properties.DamageReceivedTotalMult *= (1.0 + dmgPer);
		}
		catch (e) {}
	}

	function getTooltip()
	{
		local ret = this.character_trait.getTooltip();

		try
		{
			local actor = this.getContainer().getActor();
			local ongoing = ::Remilia.getResponsibilityOngoing(actor);
			local grief = ::Remilia.getActiveGrief(actor);
			local burden = ongoing + grief;

			if (burden <= 0)
			{
				ret.push({ id = 90, type = "text", icon = "ui/icons/special.png",
					text = "Your Kindred is safe and sound, and there is no burden on you." });
			}
			else
			{
				local neg = this.Const.UI.Color.NegativeValue;
				local flat = ::Math.floor(burden + 0.5);
				local dmgPct = ::Math.floor(burden * ::Remilia.Config.ResponsibilityDamagePer * 100 + 0.5);

				// Total effect.
				ret.push({ id = 90, type = "text", icon = "ui/tooltips/warning.png",
					text = "All attributes [color=" + neg + "]-" + flat + "[/color], causing damage [color=" + neg + "]-" + dmgPct + "%[/color], damaged [color=" + neg + "]+" + dmgPct + "%[/color]" });

				// Ongoing part, with the count of suffering Kindred.
				if (ongoing > 0)
				{
					local s = ::Remilia.getSufferingDescendants(actor);
					local detail = "It's in your blood" + s.total + "NameKindred suffers";
					if (s.frenzied > 0) detail += "（" + s.frenzied + "Famous Blood Maniac)";
					ret.push({ id = 91, type = "text", icon = "ui/icons/regular_damage.png",
						text = "Bloodline Burden: [color=" + neg + "]-" + ::Math.floor(ongoing + 0.5) + "[/color] - " + detail });
				}

				// Grief part.
				if (grief > 0)
				{
					ret.push({ id = 92, type = "text", icon = "ui/tooltips/warning.png",
						text = "Grief: [color=" + neg + "]-" + grief + "[/color] - One of your blood died in agony Kindred" });
				}
			}
		}
		catch (e) {}

		return ret;
	}
});

