// 芙兰朵露（二小姐）的加载入口。按依赖顺序 include。

::Flandre.log <- function( _message )
{
	try { ::logInfo("[Flandre] " + _message); } catch (e) {}
};

::Flandre.log("module loading (version " + ::Flandre.Version + ")");

// 顺序有依赖，不要随意调整：
//   config -> core（用 config）-> phases/impulse（用 core 的判定）
//   -> reaction（声明 IsFollowUp / IsCountering，counter.nut 会读）
//   -> combat（用 impulse/reaction 判定吸血倍率）-> skills -> hooks
::include("flandre/config.nut");
::include("flandre/core.nut");
::include("flandre/phases.nut");
::include("flandre/impulse.nut");
::include("flandre/reaction.nut");
::include("flandre/destroyer.nut");
::include("flandre/combat.nut");
::include("flandre/skill_base.nut");
::include("flandre/skills.nut");

::include("flandre/hooks/morale.nut");
::include("flandre/hooks/combat_hooks.nut");
::include("flandre/hooks/counter.nut");
::include("flandre/hooks/skin.nut");
::include("flandre/hooks/join_events.nut");
::include("flandre/hooks/origin_register.nut");
::include("flandre/hooks/night_events.nut");
::include("flandre/hooks/reapply_skills.nut");

// 棋子：把芙兰的 brush 注册进大小姐已经调稳的皮肤系统。
//
// 皮肤系统（remilia/hooks/skin.nut）是本项目调试成本最高的部分——透明棋子、hitbox 保留、
// setDirty 时机都是反复踩出来的。第一批只有一张静态立绘、不涉及阶段切换，
// 所以这里只往 SkinBrush 表里注册一个键，而不是复制 460 行精灵操作代码。
//
// 生效路径：getSkinBrushFor() 读 actor flag "remilia.skin"，查 SkinBrush 表得到 brush 名。
// 其中的阶段切换分支以 isRemiliaActor() 为条件，对芙兰为 false，会被跳过，
// 所以她稳定拿到这张静态立绘；死亡时自动取 <brush名> + "_dead"，该资源在她的 brush 里已备好。
//
// 第二批要做阶段切换时，再决定是接一个 ::Flandre 分支还是拆出独立实现。
try
{
	// 【更正 2026-07-27】早先这里写着「Squirrel 的 in 优先级低于 &&，漏括号会导致注册失败」，
	// 那个说法是错的：实测 in 的优先级高于 &&，不加括号也能正确解析。
	// 括号保留只是为了可读性与全项目写法统一，不是必需。
	if (("Remilia" in ::getroottable()) && ("SkinBrush" in ::Remilia))
	{
		// 两个阶段各注册一个键。阶段切换时只改角色的 "remilia.skin" flag 值，
		// getSkinBrushFor 原样读表即可 —— 与大小姐完全同一条代码路径，不包装任何函数。
		::Remilia.SkinBrush[::Flandre.SkinKeyP1] <- ::Flandre.Config.SkinBrushName;
		::Remilia.SkinBrush[::Flandre.SkinKeyP2] <- ::Flandre.Config.SkinBrushNameP2;
		::Remilia.SkinBrush[::Flandre.SkinKeyG2] <- ::Flandre.Config.SkinBrushNameG2;
		::Flandre.log("skin brushes registered: "
			+ ::Flandre.SkinKeyP1 + " -> " + ::Flandre.Config.SkinBrushName + " , "
			+ ::Flandre.SkinKeyP2 + " -> " + ::Flandre.Config.SkinBrushNameP2 + " , "
			+ ::Flandre.SkinKeyG2 + " -> " + ::Flandre.Config.SkinBrushNameG2);

		// 自检：把注册后的整张表打进日志，方便出问题时一眼看出键有没有进去
		try
		{
			local keys = "";
			foreach( k, v in ::Remilia.SkinBrush ) keys += k + "=" + v + " ";
			::Flandre.log("SkinBrush table now: " + keys);
		}
		catch (e) {}
	}
	else
	{
		::Flandre.log("WARNING: ::Remilia.SkinBrush not found, Flandre will use her default appearance");
	}
}
catch (e) { ::Flandre.log("skin brush register error: " + e); }

::Flandre.log("module loaded");
