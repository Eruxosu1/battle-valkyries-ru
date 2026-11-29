// 死亡时的尸体生成保护。
//
// 【2026-07-28 修复：芙兰阵亡直接崩游戏】
// 原版 human.nut::generateCorpse 第 392-402 行长这样：
//
//   local sprite_head = this.getSprite("head");
//   ...
//   Face = sprite_head.getBrush().Name,
//   Body = sprite_body.getBrush().Name,
//
// 它**默认每个角色都有 head / body 贴图**。一旦某个精灵没绑贴图，`getBrush()` 返回空对象，
// 读 `.Name` 就抛 "the index 'Name' does not exist"，整个 onDeath 中断 ->
// 引擎接着报 "A critical exception occured" -> 游戏崩。
//
// 我们的皮肤系统会把 body/head 隐藏起来只留 1 alpha 的碰撞盒，本身不删贴图；
// 真正的触发条件是角色**从一开始就没有生成外观数据**（背景里漏设 m.Faces，见
// flandre_scarlet_background.nut）。那个根因已经修了，但这条防线要留着：
// 以后任何一个新角色再漏配外观，代价应该是「尸体图不好看」，而不是「游戏崩溃」。
//
// 做法：在 generateCorpse 之前检查 head / body 精灵，缺贴图就临时补一张有效的。

// 原版一定存在的贴图名（在 data 里正则核对过引用）。body 和 head 各给一张。
::Remilia.CorpseFallbackBrush <- {
	body = "bust_body_01",
	head = "bust_head_03"
};

::Remilia.ensureCorpseSprites <- function( _actor )
{
	if (_actor == null) return;

	foreach( part in ["head", "body"] )
	{
		try
		{
			if (!_actor.hasSprite(part)) continue;

			local s = _actor.getSprite(part);
			local ok = false;

			try
			{
				// HasBrush 为 false，或者有 brush 但取不到 Name，都算「缺贴图」
				if (s.HasBrush)
				{
					local n = s.getBrush().Name;
					ok = (n != null && n != "");
				}
			}
			catch (e) { ok = false; }

			if (ok) continue;

			// 补一张一定存在的原版贴图。它是不可见的（皮肤系统把这些精灵的 alpha 压到 1），
			// 玩家看不到，只是让 generateCorpse 有东西可读。
			try
			{
				s.setBrush(::Remilia.CorpseFallbackBrush[part]);
				::Remilia.log("corpse guard: patched missing '" + part + "' brush on " + _actor.getName());
			}
			catch (e2) { ::Remilia.log("corpse guard: could not patch '" + part + "': " + e2); }
		}
		catch (e3) {}
	}
};

::Remilia.MH.hook("scripts/entity/tactical/human", function(q) {
	q.generateCorpse = @(__original) function( _tile, _fatalityType, _killer )
	{
		try
		{
			local isOurs = false;
			try { isOurs = ::Remilia.isKindred(this); } catch (e) {}
			try { if (!isOurs && ("Flandre" in ::getroottable())) isOurs = ::Flandre.isFlandreActor(this); } catch (e) {}

			// 只给我们自己的角色兜底，不去动别的 mod / 原版单位
			if (isOurs) ::Remilia.ensureCorpseSprites(this);
		}
		catch (e) { ::Remilia.log("corpse guard error: " + e); }

		return __original(_tile, _fatalityType, _killer);
	}
});

::Remilia.log("corpse guard installed");
