// 濒死反应：生命跌破阈值后触发的保命形态。
// 图标使用「禁忌的毁灭冲动.png」这张素材（按确认方案的图标重分配）。
this.flandre_reaction_effect <- this.inherit("scripts/skills/skill", {
	m = {},

	function create()
	{
		this.m.ID = "effects.flandre_reaction";
		this.m.Name = "Near-Death Response";
		this.m.Icon = "skills/flandre_impulse.png";
		this.m.IconMini = "";
		this.m.Overlay = "";
		this.m.Type = this.Const.SkillType.StatusEffect;
		this.m.Order = this.Const.SkillOrder.VeryLast;
		this.m.IsActive = false;
		this.m.IsStacking = false;
		this.m.IsRemovedAfterBattle = true;
		this.m.IsHidden = false;
	}

	function getDescription()
	{
		return "Pain does not make her retreat. It shakes loose the final lock instead. The closer she is to death, the more dangerous she becomes.";
	}

	function getTooltip()
	{
		return [
			{ id = 1, type = "title", text = this.getName() },
			{ id = 2, type = "description", text = this.getDescription() },
			{ id = 3, type = "text", icon = "ui/icons/action_points.png",
				text = "Maximum Action Points [color=" + this.Const.UI.Color.PositiveValue + "]+"
					+ ::Flandre.Config.ReactionActionPointBonus + "[/color]" },
			{ id = 4, type = "text", icon = "ui/icons/initiative.png",
				text = "Initiative [color=" + this.Const.UI.Color.PositiveValue + "]+100%[/color]" },
			{ id = 5, type = "text", icon = "ui/icons/fatigue.png",
				text = "Extra Recovery per Turn [color=" + this.Const.UI.Color.PositiveValue + "]"
					+ ::Flandre.Config.ReactionFatigueRecoveryBonus + "[/color] Fatigue" },
			{ id = 6, type = "text", icon = "ui/icons/melee_skill.png",
				text = "[color=" + this.Const.UI.Color.PositiveValue + "]Pursuit[/color]: after each active attack, make one additional attack at no cost" },
			{ id = 7, type = "text", icon = "ui/icons/health.png",
				text = "Hitpoint damage dealt by unique skills [color=" + this.Const.UI.Color.PositiveValue + "]in full[/color] is restored as Hitpoints" },
			{ id = 8, type = "text", icon = "ui/tooltips/warning.png",
				text = "[color=" + this.Const.UI.Color.NegativeValue + "]No damage reduction[/color]" }
		];
	}

	function onUpdate( _properties )
	{
		_properties.ActionPoints += ::Flandre.Config.ReactionActionPointBonus;
		_properties.Initiative = ::Math.floor(_properties.Initiative * ::Flandre.Config.ReactionInitiativeMult);
		_properties.FatigueRecoveryRate += ::Flandre.Config.ReactionFatigueRecoveryBonus;
	}
});
