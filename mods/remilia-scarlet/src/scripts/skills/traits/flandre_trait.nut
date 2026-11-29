// 芙兰朵露的「第一血裔：恶魔之妹」。
//
// 与大小姐的 trait.remilia 完全独立：ID 不同、文本不同、加成不同，
// 而且芙兰没有发展后代的能力（不参与 convert.nut 的血裔转化链）。
//
// 【重要设计】照大小姐的范式：这个特质**本身就是加成的来源**，
// onUpdate 往 _properties 上加数值，tooltip 描述的是「加成」而不是最终面板值。
//
// 三层加成全部在这里实时计算，不用「加/删状态效果」那条路：
//   1. 第一血裔基础加成（常驻）
//   2. 禁忌的毁灭冲动（裸装时）—— 按当前装备实时判定，脱装穿装自动同步
//   3. 掌中的破坏者（超过天数没击杀时）
//
// 之所以把毁灭冲动放这里而不是做成独立效果：属性由 BB 每次刷新时重算，
// 不存在「加了没删 / 删了没加」的竞态，也不需要手动换算生命上限。
// 2026-07-27 就是踩了那个坑——重复触发导致 300/300 穿甲后变成 75/150。
this.flandre_trait <- this.inherit("scripts/skills/traits/character_trait", {
	m = {},

	function create()
	{
		this.character_trait.create();
		this.m.ID = "trait.flandre";
		this.m.Name = "First Kindred: The Devil's Sister";
		this.m.Icon = "ui/traits/remilia_kindred1.png";
		this.m.Description = "The resident of the Scarlet Devil Mansion's basement, gifted with the power to \"destroy everything.\" Her strength and reason are equally extreme, so fear never shakes her. Destruction is her only sustenance; leave her too long without destroying anything, and that urge turns inward to gnaw at her.";
		this.m.Excluded = [];
		this.m.Titles = [
			"Destroyer",
			"The Basement Sister"
		];
	}

	function getName()
	{
		return this.m.Name;
	}

	function isImpulseOn()
	{
		try
		{
			local actor = this.getContainer().getActor();
			return actor != null && ::Flandre.isImpulseActive(actor);
		}
		catch (e) {}

		return false;
	}

	function getTooltip()
	{
		local ret = this.character_trait.getTooltip();
		local c = ::Flandre.Config;
		local pos = this.Const.UI.Color.PositiveValue;
		local neg = this.Const.UI.Color.NegativeValue;

		try
		{
			// ---- 与大小姐完全一致的共用加成 ----
			ret.push({ id = 80, type = "text", icon = "ui/icons/special.png",
				text = "All attributes [color=" + pos + "]+" + c.TraitAllStats + "[/color]" });

			ret.push({ id = 81, type = "text", icon = "ui/icons/fatigue.png",
				text = "Extra Recovery per Turn [color=" + pos + "]+" + c.TraitFatigueRecovery + "[/color] Fatigue" });

			ret.push({ id = 82, type = "text", icon = "ui/icons/regular_damage.png",
				text = "Damage [color=" + pos + "]+" + ::Flandre.pct(c.TraitDamageMult) + "%[/color]" });

			ret.push({ id = 83, type = "text", icon = "ui/icons/initiative.png",
				text = "Initiative [color=" + pos + "]+" + c.TraitInitiative + "[/color]" });

			ret.push({ id = 84, type = "text", icon = "ui/icons/special.png",
				text = "Experience gained [color=" + pos + "]+" + ::Flandre.pct(c.TraitXPMult) + "%[/color]" });

			ret.push({ id = 85, type = "text", icon = "ui/icons/vision.png",
				text = "[color=" + pos + "]Immune to night[/color]: unaffected by nighttime vision and ranged penalties" });

			ret.push({ id = 89, type = "text", icon = "ui/icons/armor_body.png",
				text = "[color=" + pos + "]Extraordinary Being[/color]: Injury Threshold +" + ::Flandre.pct(c.TraitInjuryThresholdMult)
					+ "%, stun resistance +100% (requires twice the proportion of damage to become disabled; there is"
					+ c.TraitStunResistChance + "% probability resistance)" });

			// ---- 二小姐独有 ----
			ret.push({ id = 86, type = "text", icon = "ui/icons/morale.png",
				text = "[color=" + pos + "]Eternal Confidence[/color]: immune to all morale changes" });

			// 禁忌的毁灭冲动的说明完全放在它自己的状态图标面板里，这里一个字都不提。

			// 掌中的破坏者：带天数计时器，玩家能看到还剩几天
			local days = 0;
			local has = false;
			try
			{
				local actor = this.getContainer().getActor();
				days = ::Flandre.getDaysSinceKill(actor);
				has = ::Flandre.hasDestroyer(actor);
			}
			catch (e) {}

			local left = c.DestroyerDays - days;
			if (left < 0) left = 0;

			ret.push({ id = 87, type = "text", icon = "ui/icons/vision.png",
				text = "[color=" + (has ? neg : pos) + "]Destroyer in Her Palm[/color]"
					+ "[color=" + (has ? neg : pos) + "]" + (days > c.DestroyerDays ? c.DestroyerDays : days)
					+ " / " + c.DestroyerDays + "days[/color]"
					+ (has
						? "　[color=" + neg + "]Effective[/color]: Maximum health -20%, active +10%, melee +10%"
						: "And [color=" + pos + "]" + left + "[/color] will take effect if there is no kill for days") });

			ret.push({ id = 88, type = "text", icon = "ui/icons/special.png",
				text = "Kill any unit to reset the timer and cancel it, [color=" + pos + "]Lifesteal is not required; kills with equipped weapons count as well.[/color]" });
		}
		catch (e) {}

		return ret;
	}

	function onUpdate( _properties )
	{
		try
		{
			local actor = this.getContainer().getActor();
			if (actor == null) return;

			local c = ::Flandre.Config;

			// ---- 1. 第一血裔共用加成：与大小姐完全一致 ----
			local net = c.TraitAllStats;
			_properties.Hitpoints     += net;
			_properties.Stamina       += net;
			_properties.Bravery       += net;
			_properties.Initiative    += net;
			_properties.MeleeSkill    += net;
			_properties.RangedSkill   += net;
			_properties.MeleeDefense  += net;
			_properties.RangedDefense += net;

			_properties.FatigueRecoveryRate += c.TraitFatigueRecovery;
			_properties.Initiative          += c.TraitInitiative;
			_properties.DamageTotalMult     *= c.TraitDamageMult;
			_properties.XPGainMult          *= c.TraitXPMult;

			// 全体血裔免疫夜晚 debuff（-2 视野 / 远程技能 ×0.7 / 远程防御 ×0.7）。
			// 机制同原版魅魔与夜视药剂：night_effect.nut 读这个标志决定是否施加惩罚。
			_properties.IsAffectedByNight = false;

			// 受伤（致残）阈值 ×2：需要两倍比例的伤害才会致残。
			// 引擎判定是 ThresholdToReceiveInjuryMult × 阈值 <= 伤害 / 最大生命，
			// 这个乘数在防御方身上，调高就更难受伤。
			_properties.ThresholdToReceiveInjuryMult *= c.TraitInjuryThresholdMult;

			// ---- 2. 禁忌的毁灭冲动（裸装时）----
			// 实时判定当前装备，所以脱装/穿装立刻同步，不需要任何手动维护。
			if (::Flandre.isImpulseActive(actor))
			{
				// 用 HitpointsMult 而不是直接乘 Hitpoints —— 这是大小姐「夜之王的优雅」的做法。
				// HitpointsMult 走 BB 的倍率通道，当前血量会跟着按比例走（100/100 -> 200/200）；
				// 直接改 Hitpoints 会绕过它，表现成 100/200 这种「加了上限没加当前血」。
				// 2026-07-27 实测踩过。
				_properties.HitpointsMult *= c.ImpulseHitpointsMult;
				_properties.Hitpoints += c.ImpulseHitpointsFlat;
				_properties.ActionPoints += c.ImpulseActionPointBonus;
			}

			// ---- 3. 掌中的破坏者（太久没击杀）----
			if (::Flandre.hasDestroyer(actor))
			{
				// 同样走倍率通道，保证当前血量按比例缩放
				_properties.HitpointsMult *= c.DestroyerHitpointsMult;
				_properties.Initiative = ::Math.floor(_properties.Initiative * c.DestroyerInitiativeMult);
				_properties.MeleeSkill = ::Math.floor(_properties.MeleeSkill * c.DestroyerMeleeMult);
			}
		}
		catch (e) {}
	}

	function onNewDay()
	{
		try
		{
			local actor = this.getContainer().getActor();

			// 掌中的破坏者：她自己那套「饥渴」，与大小姐的 processHungerDay 无关
			try { if ("tickDestroyer" in ::Flandre) ::Flandre.tickDestroyer(actor); } catch (d) {}

			if ("Remilia" in ::getroottable())
			{
				try { if ("tickHunters" in ::Remilia) ::Remilia.tickHunters(); } catch (h) {}
				try { if ("tickRosenbergCastle" in ::Remilia) ::Remilia.tickRosenbergCastle(); } catch (r) {}
			}
		}
		catch (e) {}
	}
});
