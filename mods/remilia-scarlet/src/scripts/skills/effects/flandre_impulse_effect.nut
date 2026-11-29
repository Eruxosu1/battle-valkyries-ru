// 禁忌的毁灭冲动。
//
// 【设计 2026-07-27】这个效果**常驻不移除**，靠 tooltip 反映当前是否生效。
// 之前做成「裸装时加、穿装时删」，结果穿上装备再脱下来图标回不来——因为触发同步的
// updateAppearance 在卸下装备时不一定触发。常驻之后就不存在「加回来」这回事了。
//
// 属性加成写在 flandre_trait.nut 的 onUpdate 里（按当前装备实时计算），
// 这里**不做任何属性运算**，否则会叠加两次。
// 但效果的完整说明放在这里，而不是塞进第一血裔的面板。
this.flandre_impulse_effect <- this.inherit("scripts/skills/skill", {
	m = {},

	function create()
	{
		this.m.ID = "effects.flandre_impulse";
		this.m.Name = "Forbidden Destruction Impulse";
		// 【不要再改】2026-07-27 曾以为图标标错了，把它换成 flandre_impulse.png，
		// 用户实测后反馈两个图反了。这两张图的文件名与实际画面内容并不对应：
		//   flandre_un_owen.png  → 毁灭冲动用
		//   flandre_impulse.png  → 濒死反应用
		this.m.Icon = "skills/flandre_un_owen.png";
		this.m.IconMini = "";
		this.m.Overlay = "";
		this.m.Type = this.Const.SkillType.StatusEffect;
		this.m.Order = this.Const.SkillOrder.VeryLast;
		this.m.IsActive = false;
		this.m.IsStacking = false;
		this.m.IsRemovedAfterBattle = false;
		this.m.IsHidden = false;
	}

	function isActiveNow()
	{
		try
		{
			local actor = this.getContainer().getActor();
			return actor != null && ::Flandre.isImpulseActive(actor);
		}
		catch (e) {}

		return false;
	}

	function getName()
	{
		return this.isActiveNow() ? "Forbidden Destruction Impulse" : "Forbidden Destruction Impulse (not in effect)";
	}

	function getDescription()
	{
		return this.isActiveNow()
			? "Empty hands, discarded armor. Nothing stands between her and \"destruction.\""
			: "Armor and weapons keep the urge contained. As long as she wears any of them, she is merely an unusually strong ordinary person.";
	}

	function getTooltip()
	{
		local c = ::Flandre.Config;
		local pos = this.Const.UI.Color.PositiveValue;
		local neg = this.Const.UI.Color.NegativeValue;
		local on = this.isActiveNow();
		local col = on ? pos : neg;

		local ret = [
			{ id = 1, type = "title", text = this.getName() },
			{ id = 2, type = "description", text = this.getDescription() },
			{ id = 3, type = "text", icon = "ui/icons/special.png",
				text = "Current Status: [color=" + col + "]" + (on ? "Active" : "Inactive") + "[/color]" },
			{ id = 4, type = "text", icon = "ui/tooltips/warning.png",
				text = "Activation condition: [color=" + col + "]Head and body armor must both be 0, with both hands empty[/color]" }
		];

		try
		{
			ret.push({ id = 5, type = "text", icon = "ui/icons/health.png",
				text = "Maximum Hitpoints [color=" + col + "] (Basic +" + c.ImpulseHitpointsFlat
					+ "）×" + c.ImpulseHitpointsMult + "[/color]" });

			ret.push({ id = 6, type = "text", icon = "ui/icons/action_points.png",
				text = "Maximum Action Points [color=" + col + "]+" + c.ImpulseActionPointBonus + "[/color]" });

			ret.push({ id = 7, type = "text", icon = "ui/icons/melee_skill.png",
				text = "All seven unique skills [color=" + col + "]" + (on ? "Unlocked" : "Locked") + "[/color]" });

			ret.push({ id = 8, type = "text", icon = "ui/icons/health.png",
				text = "Hitpoint damage dealt by unique skills [color=" + col + "]"
					+ ::Math.floor(c.ImpulseLifesteal * 100) + "%[/color] is restored as Hitpoints"
					+ " (increased to [color=" + col + "]"
					+ ::Math.floor(c.ReactionLifesteal * 100) + "%[/color]）" });

			// 双倍流血 / 双倍致残统一在这里说明一次，不在每个技能面板上重复。
			// 原版没有 ui/icons/bleeding.png，用它图标是空白的
			ret.push({ id = 9, type = "text", icon = "ui/icons/health.png",
				text = "All unique skills inflict [color=" + col + "]double bleeding[/color] (for "
					+ c.BleedTurns + " turns) and make [color=" + col + "]double injury checks[/color]" });

			if (!on)
			{
				ret.push({ id = 10, type = "text", icon = "ui/tooltips/warning.png",
					text = "[color=" + neg + "]Remove all armor and weapons to restore every effect above[/color]" });
			}
		}
		catch (e) {}

		return ret;
	}

	// 故意不实现 onUpdate：属性加成统一在 flandre_trait.nut 里算，两边都加会叠加两次。
});
