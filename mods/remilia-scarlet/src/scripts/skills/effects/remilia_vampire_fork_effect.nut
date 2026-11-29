this.remilia_vampire_fork_effect <- this.inherit("scripts/skills/skill", {
	m = {
		TurnsLeft = 2
	},

	function create()
	{
		this.m.ID = "effects.remilia_vampire_fork";
		this.m.Name = "Vampire Fork";
		this.m.Icon = "skills/remilia_vampire_fork.png";
		this.m.IconMini = "";
		this.m.Overlay = "";
		this.m.Type = this.Const.SkillType.StatusEffect;
		this.m.IsActive = false;
		this.m.IsStacking = false;
		this.m.IsRemovedAfterBattle = true;
	}

	function setStats( _turns )
	{
		this.m.TurnsLeft = _turns;
	}

	function getLifestealPercent()
	{
		local actor = null;
		try { actor = this.getContainer().getActor(); } catch (e) {}
		return ::Math.floor(::Remilia.getKindredMeleeLifestealFraction(actor) * 100.0 + 0.5);
	}

	function getDescription()
	{
		return "Kindred Temporarily exposes its fangs. Melee damage will restore its own health and use new Bleeding to quench its thirst.";
	}

	function getTooltip()
	{
		return [
			{ id = 1, type = "title", text = this.getName() },
			{ id = 2, type = "description", text = this.getDescription() },
			{ id = 3, type = "text", icon = "ui/icons/health.png", text = "Melee health damage [color=" + this.Const.UI.Color.PositiveValue + "]" + this.getLifestealPercent() + "%[/color] converted to treatment" },
			{ id = 4, type = "text", icon = "ui/icons/bleeding.png", text = "Applies [color= when dealing life damage" + this.Const.UI.Color.NegativeValue + "]" + ::Remilia.Config.VampireForkBleedDamage + "[/color] points Bleeding for [color=" + this.Const.UI.Color.PositiveValue + "]" + ::Remilia.Config.VampireForkBleedTurns + "[/color] turns" },
			{ id = 5, type = "text", icon = "ui/icons/special.png", text = "Each time it takes effect, it reduces itself [color=" + this.Const.UI.Color.PositiveValue + "]" + ::Remilia.Config.VampireForkHungerReliefOnHit + "[/color] A little thirsty" },
			{ id = 6, type = "text", icon = "ui/icons/special.png", text = "Ranged damage and armor damage do not drain blood." },
			{ id = 7, type = "text", icon = "ui/icons/special.png", text = "Remaining: [color=" + this.Const.UI.Color.NegativeValue + "]" + this.m.TurnsLeft + "[/color] turns" }
		];
	}

	function onTurnEnd()
	{
		if (--this.m.TurnsLeft <= 0)
		{
			this.removeSelf();
		}
	}

	function onCombatFinished()
	{
		this.removeSelf();
	}
});
