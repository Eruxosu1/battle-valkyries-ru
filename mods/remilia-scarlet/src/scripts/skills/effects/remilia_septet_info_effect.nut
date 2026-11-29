// 七重奏 —— 常驻信息面板。
//
// 与 remilia_bloody_cataclysm_effect（真正触发时才挂上的那个）分开：这个是**常驻不移除**的
// 说明面板，让玩家在没触发时也能看到触发条件、当前离阈值还有多远、以及触发后的效果。
// 它自己**不做任何属性运算**，纯展示，不会影响已经调稳的七重奏逻辑。
this.remilia_septet_info_effect <- this.inherit("scripts/skills/skill", {
	m = {},

	function create()
	{
		this.m.ID = "effects.remilia_septet_info";
		this.m.Name = "Septet for a Dead Princess";
		this.m.Icon = "skills/remilia_princess_septet.png";
		this.m.IconMini = "";
		this.m.Overlay = "";
		this.m.Type = this.Const.SkillType.StatusEffect;
		this.m.Order = this.Const.SkillOrder.VeryLast;
		this.m.IsActive = false;
		this.m.IsStacking = false;
		this.m.IsRemovedAfterBattle = false;
		this.m.IsHidden = false;
	}

	// 真正的七重奏效果挂上来之后就把说明面板藏起来，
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
			return actor != null && ::Remilia.hasCataclysm(actor);
		}
		catch (e) {}

		return false;
	}

	function getName()
	{
		return this.isTriggered() ? "Septet for a Dead Princess (Played)" : "Septet for a Dead Princess";
	}

	function getDescription()
	{
		return "Blood and death, for the princess of the dead.";
	}

	function getTooltip()
	{
		local c = ::Remilia.Config;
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
			local pct = ::Remilia.pctOf(c.CataclysmThreshold);
			local line = "Trigger: Hitpoints fall to [color=" + col + "]" + pct + "%[/color] or less";

			try
			{
				local actor = this.getContainer().getActor();
				local hp = actor.getHitpoints();
				local mx = actor.getHitpointsMax();
				if (mx > 0)
				{
					local now = ::Math.floor(hp * 100.0 / mx);
					local need = ::Math.max(0, hp - ::Math.floor(mx * c.CataclysmThreshold));
					line += on
						? "Current [color=" + pos + "]" + now + "%[/color]"
						: "Current [color=" + pos + "]" + now + "%[/color], still need to lose [color=" + neg + "]" + need + "[/color] Hitpoints";
				}
			}
			catch (e) {}

			ret.push({ id = 3, type = "text", icon = "ui/tooltips/warning.png", text = line });

			ret.push({ id = 4, type = "text", icon = "ui/icons/special.png",
				text = "Current Status: [color=" + col + "]" + (on ? "Already played" : "Not played") + "[/color] (once per battle; resets after combat)" });

			ret.push({ id = 5, type = "text", icon = "ui/icons/action_points.png",
				text = "Maximum Action Points [color=" + col + "]+" + c.CataclysmActionPointBonus + "[/color]" });

			ret.push({ id = 6, type = "text", icon = "ui/icons/initiative.png",
				text = "Initiative [color=" + col + "]+" + ::Remilia.pct(c.CataclysmInitiativeMult) + "%[/color]" });

			ret.push({ id = 7, type = "text", icon = "ui/icons/fatigue.png",
				text = "Extra Recovery per Turn [color=" + col + "]" + c.CataclysmFatigueRecoveryBonus + "[/color] Fatigue" });

			ret.push({ id = 8, type = "text", icon = "ui/icons/melee_defense.png",
				text = "Damage taken reduced [color=" + col + "]" + ::Remilia.pctOf(c.CataclysmDamageReduction) + "%[/color]" });

			ret.push({ id = 9, type = "text", icon = "ui/icons/morale.png",
				text = "[color=" + col + "] Morale is locked to self-confidence [/color], this battle will no longer waver" });

			ret.push({ id = 10, type = "text", icon = "ui/icons/health.png",
				text = "Blood Art blood-sucking[color=" + col + "] Double [/color] (when empty-handed: normal Blood Art 50%, heartbroken 100%)" });

			ret.push({ id = 11, type = "text", icon = "ui/icons/special.png",
				text = "The chess piece switches to the corresponding stage [color=" + col + "]Golden Eye Form[/color]" });
		}
		catch (e) {}

		return ret;
	}

	// 纯展示，不实现 onUpdate。真正的属性加成在 remilia_bloody_cataclysm_effect 上。
});
