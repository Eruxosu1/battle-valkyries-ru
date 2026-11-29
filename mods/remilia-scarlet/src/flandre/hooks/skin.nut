// 芙兰朵露的棋子与立绘。
//
// 【实现方式变更 2026-07-27】
// 旧写法是包装 ::Remilia.getSkinBrushFor 函数，在里面按阶段改写返回值。那样做很脆弱——
// 一旦包装没生效（重新赋值时机、其他模块提前持有引用等），整条皮肤链会静默失效，
// 表现就是「棋子和人物立绘全是默认裸体」，而且不报任何错。
//
// 现在改成走大小姐已经验证过的那条路径，一行函数都不包装：
//   1. 把两个阶段的 brush 都注册进 ::Remilia.SkinBrush 表（两个键）
//   2. 阶段切换时改角色的 "remilia.skin" flag 值，再调 refreshSkinForActor
// getSkinBrushFor 原样不动，读 flag 查表即可 —— 与大小姐完全同一条代码路径。

::Flandre.SkinKeyP1 <- "flandre";
::Flandre.SkinKeyP2 <- "flandre_p2";
// 金眼：只在濒死反应触发后使用。触发时她本来就会被推进二阶段，
// 所以芙兰不需要一阶段金眼，只有这一张。
::Flandre.SkinKeyG2 <- "flandre_g2";

// 诊断日志：皮肤链路每个决策点都记一笔，出问题时能直接从 log.html 定位到是哪一环断的。
::Flandre.skinDiag <- function( _where, _actor )
{
	try
	{
		local name = "?";
		local flag = "<none>";
		local brush = "<null>";
		try { name = _actor.getName(); } catch (e) {}
		try { if (_actor.getFlags().has("remilia.skin")) flag = "" + _actor.getFlags().get("remilia.skin"); } catch (e) {}
		try { local b = ::Remilia.getSkinBrushFor(_actor); if (b != null) brush = b; } catch (e) {}
		::Flandre.log("skin[" + _where + "] name=" + name + " flag=" + flag + " resolvedBrush=" + brush);
	}
	catch (e) {}
};

// 按当前状态应当使用的 skin 键。
//
// 优先级：濒死反应 > 二阶段 > 一阶段。
// 濒死反应触发时 reaction.nut 会顺带把她推进二阶段，所以「金眼」和「二阶段」总是同时成立，
// 这里必须先判金眼，否则永远返回普通二阶段立绘。
::Flandre.getSkinKeyForPhase <- function( _actor = null )
{
	try
	{
		if (_actor != null && ::Flandre.hasReaction(_actor)) return ::Flandre.SkinKeyG2;
	}
	catch (e) {}

	try
	{
		if (::Flandre.getPhase() >= ::Flandre.Phase.Two) return ::Flandre.SkinKeyP2;
	}
	catch (e) {}

	return ::Flandre.SkinKeyP1;
};

// 把 flag 切到当前状态对应的键并刷新棋子。阶段推进 / 濒死反应触发时调用。
::Flandre.applyPhaseSkin <- function( _actor )
{
	if (_actor == null || !::Flandre.isFlandreActor(_actor)) return;

	local key = ::Flandre.getSkinKeyForPhase(_actor);

	try
	{
		local cur = "";
		try { cur = "" + _actor.getFlags().get("remilia.skin"); } catch (e) {}

		if (cur != key)
		{
			_actor.getFlags().set("remilia.skin", key);
			::Flandre.log("skin key -> " + key);
		}
	}
	catch (e) { ::Flandre.log("applyPhaseSkin flag error: " + e); }

	try { if ("refreshSkinForActor" in ::Remilia) ::Remilia.refreshSkinForActor(_actor, true); }
	catch (e) { ::Flandre.log("applyPhaseSkin refresh error: " + e); }

	::Flandre.skinDiag("applyPhaseSkin", _actor);
};

// ---- 大地图队伍图 ----
//
// 大小姐的 partyHasSkinnedKindred() 只检查 "remilia.skin" 这个 flag 存不存在、不看值。
// 芙兰也带这个 flag，所以只有她在队时，大地图会错误地显示成大小姐的世界头像。
// 这里提供一个解析函数，由 remilia/hooks/world_party_appearance.nut 调用。
::Flandre.getWorldPartyBrush <- function()
{
	local fallback = "world_bloodfiend_lorelei_bust";
	try { fallback = ::Remilia.WorldPartyBrush; } catch (e) {}

	try
	{
		local hasRemilia = false;
		local hasFlandre = false;

		foreach( bro in ::World.getPlayerRoster().getAll() )
		{
			if (bro == null) continue;
			try { if (::Remilia.isRemiliaActor(bro)) hasRemilia = true; } catch (e) {}
			try { if (::Flandre.isFlandreActor(bro)) hasFlandre = true; } catch (e) {}
		}

		// 姐姐在队 → 沿用她的；只有妹妹 → 用妹妹自己的。
		// 大地图上不区分金眼（金眼是战斗内状态，出了战斗就没了）。
		if (!hasRemilia && hasFlandre)
		{
			return ::Flandre.getPhase() >= ::Flandre.Phase.Two
				? "world_flandre_p2_bust"
				: "world_flandre_p1_bust";
		}
	}
	catch (e) {}

	return fallback;
};

::Flandre.log("skin hook installed");
