// 掌中的破坏者：连续多日没有击杀任何单位后，破坏冲动转而侵蚀自身。
// 不叠加，任意击杀即可解除。图标复用折反射（不新增素材）。
this.flandre_destroyer_effect <- this.inherit("scripts/skills/skill", {
	m = {},

	function create()
	{
		this.m.ID = "effects.flandre_destroyer";
		this.m.Name = "Destroyer in Her Palm";
		this.m.Icon = "skills/flandre_refraction.png";
		this.m.IconMini = "";
		this.m.Overlay = "";
		this.m.Type = this.Const.SkillType.StatusEffect;
		this.m.Order = this.Const.SkillOrder.VeryLast;
		this.m.IsActive = false;
		this.m.IsStacking = false;
		this.m.IsRemovedAfterBattle = false;
		this.m.IsHidden = false;
	}

	function getDescription()
	{
		return "It has been too long since she destroyed anything. The urge has not faded; it has merely turned around and begun to gnaw at her instead.";
	}

	function getTooltip()
	{
		return [
			{ id = 1, type = "title", text = this.getName() },
			{ id = 2, type = "description", text = this.getDescription() },
			{ id = 3, type = "text", icon = "ui/icons/health.png",
				text = "Maximum Hitpoints [color=" + this.Const.UI.Color.NegativeValue + "]-20%[/color]" },
			{ id = 4, type = "text", icon = "ui/icons/initiative.png",
				text = "Initiative [color=" + this.Const.UI.Color.PositiveValue + "]+10%[/color]" },
			{ id = 5, type = "text", icon = "ui/icons/melee_skill.png",
				text = "Melee skills [color=" + this.Const.UI.Color.PositiveValue + "]+10%[/color]" },
			{ id = 6, type = "text", icon = "ui/icons/special.png",
				text = "[color=" + this.Const.UI.Color.PositiveValue + "]Killing any unit removes it[/color]. Lifesteal is not required; kills with equipped weapons count as well." }
		];
	}

	// 同禁忌的毁灭冲动：属性运算统一放在 flandre_trait.nut 的 onUpdate 里，
	// 这个效果只作显示图标，不做任何数值处理，避免叠加两次。
});
