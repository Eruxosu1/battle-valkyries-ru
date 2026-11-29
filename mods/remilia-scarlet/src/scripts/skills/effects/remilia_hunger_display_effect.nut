// A purely cosmetic combat status effect so a Kindred's Hunger is visible on the battlefield
// (the trait itself only shows in the character screen). It carries no mechanics - the actual
// Hunger melee modifiers are applied by the Remilia trait's onUpdate. Added at combat start to any
// non-frenzied lesser Kindred; a frenzied Kindred shows its own Blood Frenzy status instead.
this.remilia_hunger_display_effect <- this.inherit("scripts/skills/skill", {
	m = {},

	function create()
	{
		this.m.ID = "effects.remilia_hunger_display";
		this.m.Name = "thirsty";
		this.m.Icon = "skills/remilia_blood_mark.png";
		this.m.IconMini = "";
		this.m.Type = this.Const.SkillType.StatusEffect;
		this.m.IsActive = false;
		this.m.IsStacking = false;
		this.m.IsRemovedAfterBattle = true;
	}

	function getName()
	{
		try { return "Hungry:" + ::Remilia.getHungerStateName(::Remilia.getHunger(this.getContainer().getActor())); }
		catch (e) { return "thirsty"; }
	}

	function getDescription()
	{
		try
		{
			local actor = this.getContainer().getActor();
			local h = ::Remilia.getHunger(actor);
			local melee = ::Remilia.getHungerMeleeSkillBonus(actor);
			local dmg = ::Math.floor((::Remilia.getHungerMeleeDamageMult(actor) - 1.0) * 100.0 + 0.5);
			local hbase = ::Remilia.getHungerBaseRate(actor);
			local hrelief = ::Math.floor(::Remilia.getGenerationHungerReduction(actor) + 0.5);
			local hpenalty = ::Math.floor(::Remilia.getGenerationFrenzyPenalty(actor) + 0.5);
			local hactual = ::Remilia.getHungerPerDay(actor);
			return "This Kindred's thirst is [color=" + ::Remilia.getHungerColor(h) + "]" + h + " / " + ::Remilia.Config.HungerMax + "（" + ::Remilia.getHungerStateName(h) + ")[/color]. Current fix: Melee skills [color=" + (melee >= 0 ? this.Const.UI.Color.PositiveValue : this.Const.UI.Color.NegativeValue) + "]" + (melee >= 0 ? "+" : "") + melee + "[/color], melee damage [color=" + (dmg >= 0 ? this.Const.UI.Color.PositiveValue : this.Const.UI.Color.NegativeValue) + "]" + (dmg >= 0 ? "+" : "") + dmg + "%[/color]. Daily hunger and thirst growth: Basic +" + hbase + ", blood supply -" + hrelief + ", Bloodline Burden +" + hpenalty + ", actual +" + hactual + "(Minimum +1 daily). Enemy death and Bleeding will relieve the hunger and thirst of all Kindred.";
		}
		catch (e) { return "This Kindred is feeling horny."; }
	}

	function getTooltip()
	{
		return [
			{ id = 1, type = "title", text = this.getName() },
			{ id = 2, type = "description", text = this.getDescription() }
		];
	}
});
