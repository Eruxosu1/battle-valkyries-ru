// 折反射：激活后的反击状态，持续数回合。
// 与原版反击的区别是「只要被攻击就反击」，不看对方是否命中。
// 实际的反击执行在 flandre/hooks/counter.nut。图标复用折反射技能本体。
this.flandre_refraction_effect <- this.inherit("scripts/skills/skill", {
	m = {
		TurnsLeft = 0
	},

	function create()
	{
		this.m.ID = "effects.flandre_refraction";
		this.m.Name = "Refraction";
		this.m.Icon = "skills/flandre_refraction.png";
		this.m.IconMini = "";
		this.m.Overlay = "";
		this.m.Type = this.Const.SkillType.StatusEffect;
		this.m.Order = this.Const.SkillOrder.VeryLast;
		this.m.IsActive = false;
		this.m.IsStacking = false;
		this.m.IsRemovedAfterBattle = true;
		this.m.IsHidden = false;
	}

	function setTurns( _t )
	{
		this.m.TurnsLeft = _t;
	}

	function getDescription()
	{
		return "Everything aimed at her is reflected unchanged. Whether it hits is irrelevant; making the attack is the price.";
	}

	function getTooltip()
	{
		return [
			{ id = 1, type = "title", text = this.getName() },
			{ id = 2, type = "description", text = this.getDescription() },
			{ id = 3, type = "text", icon = "ui/icons/melee_defense.png",
				text = "[color=" + this.Const.UI.Color.PositiveValue + "]Counterattacks whenever attacked[/color], whether the attack hits or misses" },
			{ id = 4, type = "text", icon = "ui/icons/melee_skill.png",
				text = "The counterattack uses [color=" + this.Const.UI.Color.PositiveValue + "]Cerberus Scissors[/color], also piercing 2 tiles and [color="
					+ this.Const.UI.Color.NegativeValue + "]Can harm allies[/color]" },
			{ id = 5, type = "text", icon = "ui/icons/special.png",
				text = "Remaining: [color=" + this.Const.UI.Color.PositiveValue + "]" + this.m.TurnsLeft + "[/color] turns" },
			{ id = 6, type = "text", icon = "ui/tooltips/warning.png",
				text = "Only one counterattack can trigger per incoming attack; counterattacks do not trigger Pursuit." }
		];
	}

	function onTurnStart()
	{
		this.m.TurnsLeft = this.m.TurnsLeft - 1;

		if (this.m.TurnsLeft <= 0)
		{
			try { this.removeSelf(); } catch (e) {}
		}
	}
});
