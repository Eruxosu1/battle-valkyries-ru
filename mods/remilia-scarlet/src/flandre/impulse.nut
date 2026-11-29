// 禁忌的毁灭冲动 —— 裸装总开关。
//
// 【实现方式变更 2026-07-27】
// 属性加成**不再**由这里加/删状态效果来实现，而是写在 flandre_trait.nut 的 onUpdate 里
// 按当前装备实时计算。原因：旧写法（加/删效果 + 手动按比例换算生命上限）会因为
// updateAppearance 重复触发而执行两次换算——实测 300/300 穿甲后变成 75/150（正确应为 150/150）；
// 而且卸下装备时 updateAppearance 不一定触发，导致脱装后状态回不来。
//
// 现在这个文件只负责「显示用」的状态图标同步，即使图标短暂不同步也不影响实际属性。

::Flandre.hasImpulse <- function( _actor )
{
	if (_actor == null) return false;
	try { return _actor.getSkills().hasSkill(::Flandre.Config.ImpulseEffectID); }
	catch (e) { return false; }
};

// 状态图标**常驻不移除**，只保证它存在。
//
// 之前是「裸装时加、穿装时删」，结果穿上装备再脱下来图标回不来——因为触发同步的
// updateAppearance 在卸下装备时不一定触发。常驻之后就没有「加回来」这回事了：
// 图标始终在，由它自己的 getTooltip/getName 反映当前是否生效。
::Flandre.refreshImpulse <- function( _actor )
{
	if (_actor == null || !::Flandre.isFlandreActor(_actor)) return;

	local added = false;

	// 禁忌的毁灭冲动：常驻状态图标
	if (!::Flandre.hasImpulse(_actor))
	{
		try
		{
			_actor.getSkills().add(::new(::Flandre.Config.ImpulseEffectScript));
			added = true;
		}
		catch (e) { ::Flandre.log("attach impulse icon error: " + e); }
	}

	// 濒死反应：常驻信息面板（纯展示，让玩家没触发时也能看到条件与效果）
	try
	{
		if (!_actor.getSkills().hasSkill("effects.flandre_reaction_info"))
		{
			_actor.getSkills().add(::new("scripts/skills/effects/flandre_reaction_info_effect"));
			added = true;
		}
	}
	catch (e) { ::Flandre.log("attach reaction info error: " + e); }

	if (added)
	{
		try { _actor.getSkills().update(); } catch (e) {}
		::Flandre.log("status panels attached (permanent)");
	}
};

::Flandre.log("impulse loaded");
