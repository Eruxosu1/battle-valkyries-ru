// 平静之夜 / 猎杀之夜。
//
// 两个事件共享 30 天冷却：触发任意一个，两个都进入冷却。
// 选择逻辑：队伍里有大小姐 → 两者各 50%；没有大小姐 → 只可能触发猎杀之夜。

::Flandre.getLastNightEventDay <- function()
{
	try { return ::World.Flags.getAsInt(::Flandre.Config.NightEventLastDayFlag); }
	catch (e) { return 0; }
};

::Flandre.markNightEventFired <- function()
{
	try { ::World.Flags.set(::Flandre.Config.NightEventLastDayFlag, ::World.getTime().Days); }
	catch (e) { ::Flandre.log("markNightEventFired error: " + e); }
};

// 共享冷却 + 队伍里得有活着的芙兰
::Flandre.canFireNightEvent <- function()
{
	try
	{
		if (!::Flandre.hasFlandreInRoster()) return false;

		local last = ::Flandre.getLastNightEventDay();
		local now = ::World.getTime().Days;

		// 第一次（last == 0）直接放行
		if (last > 0 && now - last < ::Flandre.Config.NightEventCooldownDays) return false;
	}
	catch (e) { return false; }

	return true;
};

// ---- 平静之夜：姐妹俩永久上限微涨，没有其他增益 ----
::Flandre.applyCalmNight <- function()
{
	::Flandre.markNightEventFired();

	try
	{
		foreach( bro in ::World.getPlayerRoster().getAll() )
		{
			if (bro == null) continue;

			local isSister = false;
			try { isSister = ::Flandre.isFlandreActor(bro) || ::Remilia.isRemiliaActor(bro); }
			catch (e) { continue; }

			if (!isSister) continue;

			try
			{
				local b = bro.getBaseProperties();
				b.Hitpoints += ::Flandre.Config.CalmNightHitpointsGain;
				b.Stamina += ::Flandre.Config.CalmNightFatigueGain;
				bro.getSkills().update();
				bro.setHitpoints(bro.getHitpointsMax());
			}
			catch (e) { ::Flandre.log("calm night grant error: " + e); }
		}
	}
	catch (e) { ::Flandre.log("applyCalmNight error: " + e); }
};

// ---- 猎杀之夜：34% 红装 / 33% 野兽战利品 / 33% 秒杀队友 ----
//
// 没有人数保护，触发即判定。但如果没有可秒杀的目标（排除大小姐、玩家化身、
// 芙兰自己），那一支就改为「猎杀野兽」，避免出现什么都没发生的空事件。
::Flandre.getHuntVictimCandidates <- function()
{
	local out = [];

	try
	{
		foreach( bro in ::World.getPlayerRoster().getAll() )
		{
			if (bro == null) continue;

			try
			{
				if (::Flandre.isFlandreActor(bro)) continue;
				if (::Remilia.isRemiliaActor(bro)) continue;
				if (bro.getPlaceInFormation() == 0 && bro.isPlayerCharacter()) continue;
			}
			catch (e) {}

			// 玩家化身：BB 用 IsPlayerCharacter 标记
			try { if (bro.m.IsPlayerCharacter) continue; } catch (e) {}

			out.push(bro);
		}
	}
	catch (e) { ::Flandre.log("getHuntVictimCandidates error: " + e); }

	return out;
};

// 这一轮猎杀之夜的结果，供事件的结果画面显示。
// 事件是同步的（getResult 里算完立刻切画面），所以用一个全局槽位就够。
::Flandre.HuntResult <- { Kind = "", Detail = "" };

// 随机一件红装（命名装备）。
//
// 【2026-07-28 修复】原实现调的是 ::Const.World.Common.pickNamedItem()，
// 这个函数在原版里**根本不存在**，调用直接抛异常 -> 返回 false -> 落到野兽素材分支；
// 而野兽素材那边用的四个 *_pelt_item 脚本路径在原版里**也全都不存在**，
// ::new() 同样抛异常并被内层 try 吞掉。两条路都给不出东西，
// 表现就是用户看到的「接过来之后没有任何效果」。
//
// 原版取红装的正确写法见 arena_tournament_contract.nut：
// 把 Const.Items.Named* 三张表拼起来，再 ::new("scripts/items/" + 相对路径)。
::Flandre.grantNamedItem <- function()
{
	try
	{
		local pool = [];
		try { pool.extend(::Const.Items.NamedWeapons); } catch (e1) {}
		try { pool.extend(::Const.Items.NamedHelmets); } catch (e2) {}
		try { pool.extend(::Const.Items.NamedArmors); } catch (e3) {}

		if (pool.len() == 0) return "";

		local item = ::new("scripts/items/" + pool[::Math.rand(0, pool.len() - 1)]);
		if (item == null) return "";

		// 命名装备要先 roll 出自己的名字，否则显示为无名的基础款
		try { item.createRandomName(); } catch (e4) {}

		::World.Assets.getStash().add(item);

		local name = "a named piece of equipment";
		try { name = item.getName(); } catch (e5) {}
		::Flandre.log("hunt night named item: " + name);
		return name;
	}
	catch (e) { ::Flandre.log("grantNamedItem error: " + e); }

	return "";
};

// 野兽素材。**这些路径都已核对过存在于原版 scripts/items/misc/ 下**，
// 以后要加条目必须先确认脚本存在，否则 ::new 会静默失败。
::Flandre.BeastLoot <- [
	"scripts/items/misc/werewolf_pelt_item",
	"scripts/items/misc/hyena_fur_item",
	"scripts/items/misc/unhold_hide_item",
	"scripts/items/misc/ghoul_teeth_item",
	"scripts/items/misc/adrenaline_gland_item",
	"scripts/items/misc/poison_gland_item"
];

::Flandre.grantBeastLoot <- function()
{
	local n = ::Math.rand(2, 3);
	local names = [];

	for( local i = 0; i < n; i = ++i )
	{
		try
		{
			local item = ::new(::Flandre.BeastLoot[::Math.rand(0, ::Flandre.BeastLoot.len() - 1)]);
			if (item == null) continue;
			::World.Assets.getStash().add(item);
			try { names.push(item.getName()); } catch (e2) { names.push("loot"); }
		}
		catch (e) { ::Flandre.log("beast loot error: " + e); }
	}

	local detail = "";
	foreach( i, nm in names )
	{
		detail += (i == 0 ? "" : "、") + nm;
	}

	::Flandre.log("hunt night beast loot: " + detail);
	return detail;
};

// 返回要跳转的结果画面 ID。
::Flandre.resolveHuntNight <- function()
{
	::Flandre.markNightEventFired();
	::Flandre.HuntResult = { Kind = "", Detail = "" };

	local roll = ::Math.rand(1, 100);

	// 33% 秒杀队友——但没有合法目标时退化为猎杀野兽
	if (roll > 67)
	{
		local candidates = ::Flandre.getHuntVictimCandidates();

		if (candidates.len() > 0)
		{
			try
			{
				local victim = candidates[::Math.rand(0, candidates.len() - 1)];
				local name = victim.getName();
				::World.getPlayerRoster().remove(victim);
				::Flandre.HuntResult = { Kind = "victim", Detail = name };
				::Flandre.log("hunt night killed " + name);
				return "B";
			}
			catch (e) { ::Flandre.log("hunt night kill error: " + e); }
		}

		// 没有可下手的对象，改判野兽
		roll = 50;
	}

	if (roll <= 34)
	{
		local named = ::Flandre.grantNamedItem();
		if (named != "")
		{
			::Flandre.HuntResult = { Kind = "named", Detail = named };
			return "C";
		}
	}

	::Flandre.HuntResult = { Kind = "beast", Detail = ::Flandre.grantBeastLoot() };
	return "D";
};

// ---- 注册两个事件 ----
::Flandre.MH.hook("scripts/events/event_manager", function(q) {
	q.create = @(__original) function()
	{
		__original();

		foreach( script in [::Flandre.Config.CalmNightScript, ::Flandre.Config.HuntNightScript] )
		{
			try
			{
				this.m.Events.push(this.new(script));
				::Flandre.log("night event registered: " + script);
			}
			catch (e) { ::Flandre.log("night event register error (" + script + "): " + e); }
		}
	}
});

::Flandre.log("night events hook installed");
