// 芙兰朵露的身份判定与装备判定。
//
// 逻辑与大小姐 equipment_rules.nut 相同，但变量名与命名空间完全独立，
// 两边互不依赖，各自演进时不会互相牵连。

// ---- 身份 ----

::Flandre.actorHasTrait <- function( _actor, _traitID )
{
	if (_actor == null) return false;

	try { return _actor.getSkills().hasSkill(_traitID); }
	catch (e) {}

	return false;
};

::Flandre.isFlandreActor <- function( _actor )
{
	return ::Flandre.actorHasTrait(_actor, ::Flandre.Config.TraitID);
};

::Flandre.hasFlandreInRoster <- function()
{
	try
	{
		foreach( bro in ::World.getPlayerRoster().getAll() )
		{
			if (bro != null && ::Flandre.isFlandreActor(bro))
			{
				return true;
			}
		}
	}
	catch (e) {}

	return false;
};

// ---- 装备判定（裸装 = 空手 + 无甲，比大小姐的「只看空手」更严格）----

::Flandre.getEquippedItem <- function( _actor, _slot )
{
	if (_actor == null) return null;

	try { return _actor.getItems().getItemAtSlot(_slot); }
	catch (e) {}

	return null;
};

::Flandre.getItemArmorMax <- function( _item )
{
	if (_item == null) return 0;

	try { return _item.getArmorMax(); }
	catch (e) {}

	try { return _item.getConditionMax(); }
	catch (e) {}

	return 0;
};

::Flandre.getEquippedArmorMax <- function( _actor )
{
	local total = 0;
	try { total += ::Flandre.getItemArmorMax(::Flandre.getEquippedItem(_actor, ::Const.ItemSlot.Head)); } catch (e) {}
	try { total += ::Flandre.getItemArmorMax(::Flandre.getEquippedItem(_actor, ::Const.ItemSlot.Body)); } catch (e) {}
	return total;
};

::Flandre.hasNoArmor <- function( _actor )
{
	return ::Flandre.getEquippedArmorMax(_actor) <= ::Flandre.Config.ImpulseArmorMax;
};

::Flandre.hasNoWeapons <- function( _actor )
{
	try
	{
		return ::Flandre.getEquippedItem(_actor, ::Const.ItemSlot.Mainhand) == null
			&& ::Flandre.getEquippedItem(_actor, ::Const.ItemSlot.Offhand) == null;
	}
	catch (e) {}

	return false;
};

// 「禁忌的毁灭冲动」= 裸装状态本身。第一批还没有消费方，先把判定准备好。
::Flandre.isImpulseActive <- function( _actor )
{
	return ::Flandre.isFlandreActor(_actor)
		&& ::Flandre.hasNoArmor(_actor)
		&& ::Flandre.hasNoWeapons(_actor);
};

// ---- 属性写入 ----
//
// 与大小姐不同：大小姐走「背景加成叠在 BB 随机基础值上」，面板值每档浮动；
// 芙兰按确认的方案直接写死最终面板值，便于验收与平衡。
::Flandre.applyFixedAttributes <- function( _bro )
{
	if (_bro == null) return;

	local a = ::Flandre.Config.Attributes;
	local b = _bro.getBaseProperties();

	try
	{
		b.Hitpoints     = a.Hitpoints;
		b.Stamina       = a.Stamina;
		b.Bravery       = a.Bravery;
		b.Initiative    = a.Initiative;
		b.MeleeSkill    = a.MeleeSkill;
		b.RangedSkill   = a.RangedSkill;
		b.MeleeDefense  = a.MeleeDefense;
		b.RangedDefense = a.RangedDefense;
	}
	catch (e) { ::Flandre.log("applyFixedAttributes base error: " + e); }

	try { _bro.m.Fatigue = 0; } catch (e2) {}
	try { _bro.getSkills().update(); } catch (e3) {}

	// 注意：这里**不要**设当前生命值。此刻特质加成、裸装倍率都还没算进去，
	// 设成基础值 150 之后最大值会变成 675，显示成 150/675。
	// 当前生命统一在 makeFlandre 的最末尾、所有加成都生效之后再拉满。
};

::Flandre.grantTalentsAndLevels <- function( _bro )
{
	if (_bro == null) return;

	try
	{
		local talents = _bro.getTalents();
		talents.resize(::Const.Attributes.COUNT, 0);

		foreach( key, stars in ::Flandre.Config.Talents )
		{
			if (key in ::Const.Attributes)
			{
				talents[::Const.Attributes[key]] = stars;
			}
		}

		// 【不要调用 fillTalentValues()】
		//
		// 它的作用是「随机挑 3 个还没有星的天赋槽填上星」，实现是：
		//     for( local done = 0; done < 3; ) { i = rand(...); if (Talents[i] == 0) {... done++} }
		// 注意 resize(COUNT, 0) 只给**新增**槽位填 0，不会清零已有值。
		//
		// 我们上面已经把全部 8 个属性的天赋星都设满了，于是 Talents[i] == 0 永远不成立，
		// done 永远到不了 3 —— **死循环，游戏卡在加载界面**。
		//
		// 2026-07-27 实测：之前写成 fillTalentValues(2, true) 会因参数不符立刻抛异常，
		// 反而把这个死循环盖住了；把参数"Correct"之后新游戏直接卡死在「Placing abandoned fortresses」。
		// 既然天赋是手动设定的，这个随机填充函数本来就不该调。
	}
	catch (e) { ::Flandre.log("talents error: " + e); }

	try
	{
		local targetLevel = ::Math.max(1, ::Flandre.Config.StartLevel);
		_bro.m.Level = targetLevel;
		_bro.m.LevelUps = targetLevel - 1;
		_bro.m.PerkPoints = ::Flandre.Config.StartPerkPoints;
		_bro.m.Attributes = [];
		_bro.fillAttributeLevelUpValues(::Const.XP.MaxLevelWithPerkpoints - 1);
	}
	catch (e2) { ::Flandre.log("levels error: " + e2); }
};

// ---- 统一的角色构建入口 ----
//
// 入队事件与两个起源（恶魔之妹、红魔馆来客）都走这里，避免三处各写一遍导致漂移。
// 第三批的专属技能组接上后，只要在这个函数里追加授予逻辑，三个入口自动全部生效。
::Flandre.makeFlandre <- function( _bro )
{
	if (_bro == null)
	{
		return null;
	}

	try { _bro.m.HireTime = ::Time.getVirtualTimeF(); } catch (e) {}

	// 必需：setStartValuesEx 生成脸/发/体型/外观数据。
	// 缺了它角色是「无外观」状态——头像变默认裸体，onHired() 还会抛异常。
	// 第二个参数 false = 不随机人格特质。
	try { _bro.setStartValuesEx([::Flandre.Config.Background], false); }
	catch (e0) { ::Flandre.log("makeFlandre setStartValuesEx error: " + e0); }

	// 性别要在设名字之前，否则性别重roll会把名字冲掉。0=男 1=女。
	try { _bro.setGender(1, true); } catch (e1) {}
	try { _bro.setName(::Flandre.Config.Name); } catch (e2) {}
	try { _bro.setTitle(::Flandre.Config.Title); } catch (e3) {}
	try { _bro.setPlaceInFormation(2); } catch (e4) {}   // 前排：近战切入位

	// 第一血裔：恶魔之妹（承载永不动摇与掌中的破坏者）
	try
	{
		local trait = ::new("scripts/skills/traits/flandre_trait");
		if (!_bro.getSkills().hasSkill(trait.getID()))
		{
			_bro.getSkills().add(trait);
		}
	}
	catch (te) { ::Flandre.log("makeFlandre trait error: " + te); }

	try { ::Flandre.grantTalentsAndLevels(_bro); } catch (e5) { ::Flandre.log("makeFlandre levels error: " + e5); }
	try { ::Flandre.applyFixedAttributes(_bro); } catch (e6) { ::Flandre.log("makeFlandre attributes error: " + e6); }

	// 专属技能组：七个一次性全给，永远留在技能栏（固定槽位 201-207）。
	// 未达阶段 / 未裸装时由技能自己的 isUsable() 置灰，而不是移除，
	// 这样快捷键位置始终稳定，也让玩家提前看到将要解锁的东西。
	try { ::Flandre.grantAllSkills(_bro); } catch (sk) { ::Flandre.log("makeFlandre skills error: " + sk); }

	// 裸装状态开局就同步一次（她开局是空手无甲的，所以通常会直接进入毁灭冲动）
	try { ::Flandre.refreshImpulse(_bro); } catch (ip) {}

	// 棋子：复用大小姐已调稳的皮肤系统，只是换一个 skin 键（一阶段）。
	try { _bro.getFlags().set("remilia.skin", ::Flandre.SkinKeyP1); } catch (e7) {}
	try { _bro.getSkills().update(); } catch (e8) {}
	try { if ("refreshSkinForActor" in ::Remilia) ::Remilia.refreshSkinForActor(_bro, true); } catch (e9) {}

	// 全部加成（特质 + 裸装倍率）都生效之后，再把当前生命拉满。
	// 顺序很重要：早于这一步设置会得到 150/675 这种「上限涨了当前没涨」的结果。
	try
	{
		_bro.getSkills().update();
		_bro.setHitpoints(_bro.getHitpointsMax());
		::Flandre.log("final HP " + _bro.getHitpoints() + "/" + _bro.getHitpointsMax());
	}
	catch (hp) { ::Flandre.log("final HP error: " + hp); }

	// 诊断：立绘链路是否成功解析出 brush，出问题时从 log.html 一眼可见
	try { if ("skinDiag" in ::Flandre) ::Flandre.skinDiag("makeFlandre", _bro); } catch (e10) {}

	return _bro;
};

// 起源开局时关掉对应的入队事件，避免「已经在队伍里了还弹她入队」。
// 两个入队事件本身也有 hasXInRoster 自守卫，这里是提前落 flag 的双保险。
::Flandre.closeJoinEvent <- function()
{
	try { ::World.Flags.set(::Flandre.Config.JoinEventDoneFlag, true); }
	catch (e) { ::Flandre.log("closeJoinEvent error: " + e); }
};

::Flandre.closeRemiliaJoinEvent <- function()
{
	try
	{
		if (("Remilia" in ::getroottable()) && ("JoinEventDoneFlag" in ::Remilia))
		{
			::World.Flags.set(::Remilia.JoinEventDoneFlag, true);
		}
	}
	catch (e) { ::Flandre.log("closeRemiliaJoinEvent error: " + e); }
};

::Flandre.log("core loaded");
