// 让两姐妹在「玩家队伍强度」里各按 SisterStrengthMen 个人计算。
//
// 【为什么是这个 hook 点】
// 原版把敌人规模挂在 **强度** 上，不是人数：
//   world_entity.updateStrength()  ->  m.Strength = sum(m.Troops[].Strength)
//   world_entity.getStrength()     ->  return m.Strength
//   contract.getScaledDifficultyMult() = min(5.0, max(0.75, 0.94 * (0.01*强度)^0.89)) * 难度系数
//   event.getScaledDifficultyMult()    = 0.4*名声项 + 0.6*(0.01*强度)^0.9 + min(0.5, 天数*0.005)
//   然后 spawnEntity(格子, 名字, false, Const.World.Spawn.X, 基础预算 * 该倍率)
//     例：send_greenskin_army_action 的兽人大军 = rand(80,120) * 倍率
// m.Troops.len()（人数）只用于地图标签 "Name(N)" 和少数据点防守判定，**不进难度公式**。
//
// player_party 不重载 updateStrength / getStrength（把编译后的 player_party.cnut 拆出来查过，
// 没有这些标识符），所以它继承 world_entity 那一份 —— hook 基类一处即可覆盖玩家队伍。
// contract.nut:448 在读取前会主动调一次 getPlayer().updateStrength()，所以这里的加成一定被看到。
//
// updateStrength() 每次先把 m.Strength 清零再求和，所以「调完原函数再加」是幂等的，
// 不会随调用次数累积漂移。
//
// 【曲线是次线性的】指数 0.89，强度 ×1.5 只让敌人预算 ×1.43，且倍率上限 5.0。
// 所以这个改动是「稳步变难」，不会突然失控。

::Remilia.SisterStrengthLastLogged <- -1;

// 一个姐妹应额外折算的强度。用「队伍当前的人均强度」换算，避免依赖
// 「一个玩家佣兵值多少 Strength」这个我们无法从编译脚本里读到的常量。
::Remilia.getCovenStrengthBonus <- function( _party )
{
	local c = ::Remilia.Config;
	if (!c.SisterStrengthEnabled) return 0;

	local troops = 0;
	local total = 0;
	try { troops = _party.getTroops().len(); } catch (e) { return 0; }
	try { total = _party.getStrength(); } catch (e) { return 0; }
	if (troops <= 0 || total <= 0) return 0;          // 兵员表是空的，没法换算，直接放弃

	local perMan = total.tofloat() / troops.tofloat();

	local sisters = 0;
	try
	{
		foreach( bro in ::World.getPlayerRoster().getAll() )
		{
			if (bro == null) continue;
			try { if (!bro.isAlive()) continue; } catch (e2) { continue; }
			local isSister = false;
			try { if (::Remilia.isRemiliaActor(bro)) isSister = true; } catch (e3) {}
			if (!isSister) { try { if (::Flandre.isFlandreActor(bro)) isSister = true; } catch (e4) {} }
			if (isSister) sisters++;
		}
	}
	catch (e) { return 0; }

	if (sisters <= 0) return 0;

	// 各按 SisterStrengthMen 个人算 = 在她自己那一份之外再加 (Men - 1) 份
	local extraMen = (c.SisterStrengthMen - 1) * sisters;
	if (extraMen <= 0) return 0;
	return ::Math.floor(perMan * extraMen);
};

::Remilia.MH.hook("scripts/entity/world/world_entity", function(q) {
	q.updateStrength = @(__original) function()
	{
		__original();

		try
		{
			if (!this.isPlayerControlled()) return;

			local bonus = ::Remilia.getCovenStrengthBonus(this);
			if (bonus <= 0) return;

			local before = this.m.Strength;
			this.m.Strength = this.m.Strength + bonus;

			// 诊断：只在数值变化时记一笔，updateStrength 调用很频繁，不能每次都写日志。
			if (::Remilia.SisterStrengthLastLogged != this.m.Strength)
			{
				::Remilia.SisterStrengthLastLogged = this.m.Strength;
				::Remilia.log("[Strength] player " + before + " -> " + this.m.Strength
					+ " (troops=" + this.getTroops().len() + " bonus=" + bonus + ")");
			}
		}
		catch (e) { ::Remilia.log("party strength hook error: " + e); }
	}
});

::Remilia.log("party strength hook installed");
