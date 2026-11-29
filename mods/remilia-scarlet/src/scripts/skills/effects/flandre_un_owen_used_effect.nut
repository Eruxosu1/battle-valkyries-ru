// U.N.Owen 的每场战斗使用次数计数器。
// 参考大小姐 remilia_gungnir_used_effect 的一次性标志，改成带计数的版本。
this.flandre_un_owen_used_effect <- this.inherit("scripts/skills/skill", {
	m = {
		Uses = 0
	},

	function create()
	{
		this.m.ID = "effects.flandre_un_owen_used";
		this.m.Name = "U.N.Owen (used)";
		this.m.Icon = "skills/flandre_un_owen_sw.png";
		this.m.IconMini = "";
		this.m.Overlay = "";
		this.m.Type = this.Const.SkillType.StatusEffect;
		this.m.Order = this.Const.SkillOrder.VeryLast;
		this.m.IsActive = false;
		this.m.IsStacking = false;
		this.m.IsRemovedAfterBattle = true;
		this.m.IsHidden = false;
	}

	function getUses()
	{
		return this.m.Uses;
	}

	function addUse()
	{
		this.m.Uses = this.m.Uses + 1;
	}

	function getRemaining()
	{
		local max = ::Flandre.Config.Skills.UNOwen.MaxUses;
		local left = max - this.m.Uses;
		return left < 0 ? 0 : left;
	}

	function getDescription()
	{
		return "She has already grasped other people's \"eyes\" a few times. That is not something she can do often in a single battle.";
	}

	function getTooltip()
	{
		return [
			{ id = 1, type = "title", text = this.getName() },
			{ id = 2, type = "description", text = this.getDescription() },
			{ id = 3, type = "text", icon = "ui/icons/special.png",
				text = "Uses remaining this battle: [color=" + (this.getRemaining() > 0 ? this.Const.UI.Color.PositiveValue : this.Const.UI.Color.NegativeValue)
					+ "]" + this.getRemaining() + " / " + ::Flandre.Config.Skills.UNOwen.MaxUses + "[/color]" }
		];
	}
});
