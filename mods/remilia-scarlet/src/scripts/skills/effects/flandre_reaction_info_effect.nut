// 濒死反应 —— 常驻信息面板。
//
// 与 flandre_reaction_effect（真正生效时才挂上的那个）分开：这个是**常驻不移除**的说明面板，
// 让玩家在没触发的时候也能看到触发条件、当前血量距离阈值还有多远、以及触发后会得到什么。
// 它自己**不做任何属性运算**，纯展示。
this.flandre_reaction_info_effect <- this.inherit("scripts/skills/skill", {
	m = {},

	function create()
	{
		this.m.ID = "effects.flandre_reaction_info";
		this.m.Name = "Near-Death Response";
		// 与 flandre_reaction_effect 用同一张（见 flandre_impulse_effect 里的说明，不要再换）
		this.m.Icon = "skills/flandre_impulse.png";
		this.m.IconMini = "";
		this.m.Overlay = "";
		this.m.Type = this.Const.SkillType.StatusEffect;
		this.m.Order = this.Const.SkillOrder.VeryLast;
		this.m.IsActive = false;
		this.m.IsStacking = false;
		this.m.IsRemovedAfterBattle = false;
		this.m.IsHidden = false;
	}

	// 真正的濒死反应效果挂上来之后就把说明面板藏起来，
	// 否则同一张图标会并排出现两个，看起来像 bug。
	function isHidden()
	{
		return this.isTriggered();
	}

	function isTriggered()
	{
		try
		{
			local actor = this.getContainer().getActor();
			return actor != null && ::Flandre.hasReaction(actor);
		}
		catch (e) {}

		return false;
	}

	function getName()
	{
		return this.isTriggered() ? "Near-Death Response (triggered)" : "Near-Death Response";
	}

	function getDescription()
	{
		return this.isTriggered()
			? "The lock has already broken. The closer she is to death, the more dangerous she becomes."
			: "Pain will not make her retreat. The true danger begins when she is close to breaking.";
	}

	function getTooltip()
	{
		local c = ::Flandre.Config;
		local pos = this.Const.UI.Color.PositiveValue;
		local neg = this.Const.UI.Color.NegativeValue;
		local on = this.isTriggered();
		local col = on ? pos : neg;

		local ret = [
			{ id = 1, type = "title", text = this.getName() },
			{ id = 2, type = "description", text = this.getDescription() }
		];

		try
		{
			// 触发条件 + 当前离阈值还有多远
			local pct = ::Flandre.pctOf(c.ReactionThreshold);
			local cur = "?";
			local line = "Trigger: Hitpoints fall to [color=" + col + "]" + pct + "%[/color] or less";

			try
			{
				local actor = this.getContainer().getActor();
				local hp = actor.getHitpoints();
				local mx = actor.getHitpointsMax();
				if (mx > 0)
				{
					local now = ::Math.floor(hp * 100.0 / mx);
					local need = ::Math.max(0, hp - ::Math.floor(mx * c.ReactionThreshold));
					line += on
						? "Current [color=" + pos + "]" + now + "%[/color]"
						: "Current [color=" + pos + "]" + now + "%[/color], still need to lose [color=" + neg + "]" + need + "[/color] Hitpoints";
				}
			}
			catch (e) {}

			ret.push({ id = 3, type = "text", icon = "ui/tooltips/warning.png", text = line });

			ret.push({ id = 4, type = "text", icon = "ui/icons/special.png",
				text = "Current Status: [color=" + col + "]" + (on ? "Triggered" : "Not Triggered") + "[/color] (once per battle; resets after combat)" });

			ret.push({ id = 5, type = "text", icon = "ui/icons/action_points.png",
				text = "Maximum Action Points [color=" + col + "]+" + c.ReactionActionPointBonus + "[/color]" });

			ret.push({ id = 6, type = "text", icon = "ui/icons/initiative.png",
				text = "Initiative [color=" + col + "]+" + ::Flandre.pct(c.ReactionInitiativeMult) + "%[/color]" });

			ret.push({ id = 7, type = "text", icon = "ui/icons/fatigue.png",
				text = "Extra Recovery per Turn [color=" + col + "]" + c.ReactionFatigueRecoveryBonus + "[/color] Fatigue" });

			ret.push({ id = 8, type = "text", icon = "ui/icons/melee_skill.png",
				text = "[color=" + col + "]Pursuit[/color]: after each active attack, make one additional attack at no cost" });

			ret.push({ id = 9, type = "text", icon = "ui/icons/health.png",
				text = "The exclusive skill blood-stealing is upgraded to [color=" + col + "]" + ::Flandre.pctOf(c.ReactionLifesteal) + "%[/color]" });

			ret.push({ id = 10, type = "text", icon = "ui/icons/special.png",
				text = "If still in Phase One, [color=" + col + "]enter Phase Two immediately[/color]" });

			ret.push({ id = 11, type = "text", icon = "ui/tooltips/warning.png",
				text = "[color=" + neg + "]No damage reduction[/color]. This is an offensive last stand, not a defensive one." });
		}
		catch (e) {}

		return ret;
	}

	// 纯展示，不实现 onUpdate。真正的属性加成在 flandre_reaction_effect 上。
});
