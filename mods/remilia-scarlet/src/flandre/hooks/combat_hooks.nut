// 芙兰朵露的战斗相关 hook，集中在一个文件里便于对照。
//
// 与大小姐各 hook 各自独立：Modern Hooks 的 @(__original) 是包装语义而非覆盖，
// 同一函数被两边 hook 会链式套娃、两层都执行。所以每个包装函数开头都必须先判断
// 「这不是我的角色」并立刻放行，否则会干扰大小姐。

// ---- 击杀：阶段推进 + 掌中的破坏者复位 ----
::Flandre.MH.hook("scripts/entity/tactical/actor", function(q) {
	q.onDeath = @(__original) function( _killer, _skill, _tile, _fatalityType )
	{
		__original(_killer, _skill, _tile, _fatalityType);

		try
		{
			if (_killer != null && ::Flandre.isFlandreActor(_killer))
			{
				// 任意击杀都算，不要求裸装、不要求吸血、不要求专属技能
				::Flandre.addKill(_killer);
				::Flandre.satisfyDestroyer(_killer);
			}
		}
		catch (e) { ::Flandre.log("onDeath hook error: " + e); }
	}

	// ---- 受伤：濒死反应触发 ----
	//
	// 从 pre-damage 时机触发，让触发的那一击本身就吃到效果。
	q.onDamageReceived = @(__original) function( _attacker, _skill, _hitInfo )
	{
		try
		{
			if (::Flandre.isFlandreActor(this))
			{
				::Flandre.applyReactionPreDamage(this, _hitInfo);
			}
		}
		catch (e) { ::Flandre.log("reaction pre-damage error: " + e); }

		return __original(_attacker, _skill, _hitInfo);
	}

	// ---- 折反射：被攻击即反击，无论对方是否命中 ----
	//
	// 【2026-07-28 修复：折反射从来没生效过】
	// 原来挂在 onDamageReceived 上，但那个回调**只有攻击命中时才会被调用**——
	// 而折反射的整个卖点就是「无论对方是否命中都反击」，所以未命中时永远不触发，
	// 命中时又常常已经把芙兰打死/打进濒死了，观感上就是「完全没反应」。
	//
	// 正确时机是 onAttacked：原版 skill.nut::attackEntity 在**掷命中骰之前**就调它，
	// 命中与否都会走到，正好对应「只要被攻击就折回去」。
	//
	// 【但 tryCounter 只排期，不同步打伤害】我们现在是站在攻击者的 attackEntity 中途，
	// 在这里把攻击者打死会让它回去之后崩掉（详见 hooks/counter.nut 的注释与冷启动文档 §5.42）。
	// 不要把 counter.nut 里的 scheduleEvent 改回直接调用。
	q.onAttacked = @(__original) function( _attacker )
	{
		__original(_attacker);

		try
		{
			if (::Flandre.isFlandreActor(this) && _attacker != null)
			{
				::Flandre.tryCounter(this, _attacker);
			}
		}
		catch (e) { ::Flandre.log("counter error: " + e); }
	}

	// ---- 回合开始：同步裸装状态 ----
	q.onTurnStart = @(__original) function()
	{
		__original();

		try
		{
			if (::Flandre.isFlandreActor(this)) ::Flandre.refreshImpulse(this);
		}
		catch (e) {}
	}
});

// ---- 战斗结束：重置阶段与击杀计数 ----
::Flandre.MH.hook("scripts/states/tactical_state", function(q) {
	q.onBattleEnded = @(__original) function()
	{
		try { ::Flandre.resetBattle(); }
		catch (e) { ::Flandre.log("resetBattle error: " + e); }

		return __original();
	}
});

// ---- 装备变动：立刻同步裸装状态 ----
//
// 玩家在装备界面脱下/穿上东西时要马上生效，不能等到下一回合。
::Flandre.MH.hook("scripts/items/item_container", function(q) {
	q.updateAppearance = @(__original) function()
	{
		__original();

		try
		{
			local actor = this.getActor();
			if (actor != null && ::Flandre.isFlandreActor(actor))
			{
				::Flandre.refreshImpulse(actor);
			}
		}
		catch (e) {}
	}
});

::Flandre.log("combat hooks installed");
