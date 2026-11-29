// Central loader for the Remilia mod. Include feature files here in order.

// Simple logger. Always writes to log.html so we can confirm things during development.
::Remilia.log <- function( _message )
{
	try { ::logInfo("[Remilia] " + _message); } catch (e) {}
};

::Remilia.log("mod loaded (version " + ::Remilia.Version + ")");

// 倍率 -> 百分比整数。**必须四舍五入，不能直接 floor。**
//
// 1.05 在 IEEE754 里是 1.05000000000000004...，(1.05 - 1.0) * 100 算出来是 4.99999...，
// 直接 ::Math.floor 会显示成 4%；2.00 会显示成 99%、1.50 会显示成 49%。
// 2026-07-27 用户实测反馈「伤害加成怎么是 4%」，根因就是这个。全部 tooltip 百分比走这两个函数。
::Remilia.pct <- function( _mult )
{
	return ::Math.floor((_mult - 1.0) * 100.0 + 0.5);
};

// 小数直接当百分比（0.25 -> 25），同样四舍五入。
::Remilia.pctOf <- function( _ratio )
{
	return ::Math.floor(_ratio * 100.0 + 0.5);
};

// --- feature includes ---
::include("remilia/config.nut");
::include("remilia/blood.nut");
::include("remilia/pool.nut");
::include("remilia/kindred.nut");
::include("remilia/hunger.nut");
::include("remilia/responsibility.nut");
::include("remilia/hunters.nut");
::include("remilia/rosenberg.nut");
::include("remilia/tohit.nut");
::include("remilia/arts.nut");
::include("remilia/phases.nut");
::include("remilia/cataclysm.nut");
::include("remilia/equipment_rules.nut");
::include("remilia/perks.nut");
::include("remilia/convert.nut");
::include("remilia/hooks/stun_resistance.nut");
::include("remilia/hooks/corpse_guard.nut");
::include("remilia/hooks/lifesteal.nut");
::include("remilia/hooks/riposte_guard.nut");
::include("remilia/hooks/finsterfang_ap.nut");
::include("remilia/hooks/reapply_skills.nut");
::include("remilia/hooks/no_provisions.nut");
::include("remilia/hooks/pool_gain.nut");
::include("remilia/hooks/party_strength.nut");
::include("remilia/hooks/pool_ui.nut");
::include("remilia/hooks/origin_register.nut");
::include("remilia/hooks/join_events.nut");
::include("remilia/hooks/skin.nut");
::include("remilia/hooks/world_party_appearance.nut");
::include("remilia/hooks/debug_grant.nut");
::include("remilia/hooks/debug_spawn.nut");
