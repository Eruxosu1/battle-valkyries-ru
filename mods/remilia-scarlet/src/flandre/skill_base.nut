// 技能公共逻辑（函数形式，不用类继承）。
//
// 【为什么不用基类 2026-07-27】
// 原先做成 flandre_skill 基类、7 个技能再继承它，是两级继承：
//   flandre_xxx_skill -> flandre_skill -> scripts/skills/skill
// BB 的 inherit 把父类塞进「以父类名命名的成员」，所以基类里写的 this.skill.getTooltip()
// 在孙类实例上取不到 this.skill，一调用就抛异常 —— 表现是「技能图标在，鼠标放上去没有任何面板」。
//
// 现在 7 个技能全部直接继承 scripts/skills/skill（单级），公共逻辑走下面这些函数。

// 倍率 -> 百分比整数。**必须四舍五入，不能直接 floor。**
//
// 1.05 在 IEEE754 里是 1.05000000000000004...，(1.05 - 1.0) * 100 算出来是 4.99999...，
// 直接 ::Math.floor 会显示成 4%；同理 2.00 会显示成 99%。
// 2026-07-27 用户实测反馈「伤害加成怎么是 4%」「经验也是 4%」，根因就是这个。
::Flandre.pct <- function( _mult )
{
	return ::Math.floor((_mult - 1.0) * 100.0 + 0.5);
};

// 小数直接当百分比（0.25 -> 25），同样四舍五入。
::Flandre.pctOf <- function( _ratio )
{
	return ::Math.floor(_ratio * 100.0 + 0.5);
};

::Flandre.skillSpec <- function( _key )
{
	try { return ::Flandre.Config.Skills[_key]; }
	catch (e) {}
	return null;
};

// 技能创建时的公共字段设置。_skill 是技能实例本身。
::Flandre.setupSkill <- function( _skill, _key, _const )
{
	local spec = ::Flandre.skillSpec(_key);
	if (spec == null) return;

	_skill.m.ID = "actives.flandre_" + _key;
	_skill.m.Name = spec.Name;
	_skill.m.Description = spec.Desc;
	_skill.m.Icon = spec.Icon;
	// 置灰图必须设，否则技能不可用时按钮渲染成空白
	_skill.m.IconDisabled = spec.IconDisabled;
	_skill.m.Overlay = "";
	_skill.m.Type = _const.SkillType.Active;
	// 固定槽位：解锁与否都不移动，快捷键位置稳定
	_skill.m.Order = _const.SkillOrder.First + spec.Order;
	_skill.m.IsActive = true;
	_skill.m.IsStacking = false;
	_skill.m.IsWeaponSkill = false;
	_skill.m.IsUsingHitchance = false;
	_skill.m.IsIgnoredAsAOO = true;
	_skill.m.IsVisibleTileNeeded = false;
	_skill.m.IsSerialized = false;
	_skill.m.ActionPointCost = spec.AP;
	_skill.m.FatigueCost = spec.Fatigue;

	local shape = spec.Shape;
	_skill.m.IsAttack = shape != "self_buff";
	_skill.m.IsShowingProjectile = false;

	// ---- 目标选择 ----
	//
	// 【2026-07-28 重做】
	// 之前只有 target / target_aoe / leap_aoe 三种形态是 IsTargeted，随机系技能（禁果、
	// 地狱犬之剪）和自身 AOE（莱瓦汀）点一下就直接放，既没有可选范围提示，也不像别的技能。
	// 现在除了纯自身增益（折反射），**全部形态都要玩家先点一个格子**；
	// 区别只在于随机系技能的实际攻击对象是在结算时随机挑的，跟点在哪一格无关。
	//
	// 另外一个必须设的字段是 IsTargetingActor —— 原版默认 **true**，意思是「只能点在有单位的格子上」。
	// 吸血鬼突袭要点空地，之前没把它置 false，表现就是「完全无法选择位置移动」。
	// 2026-07-28 实测踩过，大小姐的同名技能一直设了这个字段所以正常。
	_skill.m.IsTargeted = shape != "self_buff";
	_skill.m.IsAOE = (shape == "target_aoe" || shape == "self_aoe" || shape == "leap_aoe" || shape == "random_line");
	// 只有 U.N.Owen（shape = target）是真正指定单体的，必须点在敌人身上；
	// 其余都允许点空地（随机系点哪都行、突袭必须点空地）。
	_skill.m.IsTargetingActor = (shape == "target");
	// 位移技不触发借机攻击
	_skill.m.IsDisengagement = (shape == "leap_aoe");

	if (!_skill.m.IsTargeted)
	{
		_skill.m.MinRange = 0;
		_skill.m.MaxRange = 0;
	}
	else if (shape == "self_aoe")
	{
		// 自身为中心的 AOE：可选范围就是半径本身
		_skill.m.MinRange = 1;
		_skill.m.MaxRange = ("Radius" in spec) ? spec.Radius : 1;
	}
	else
	{
		_skill.m.MinRange = 1;
		_skill.m.MaxRange = ("Range" in spec) ? spec.Range : 1;
	}
};

// ---- 目标合法性 ----
//
// 七个技能的 onVerifyTarget 都调它，规则集中在这里一处。
// 注意：调用方要先调 this.skill.onVerifyTarget(...) 做原版的基础检查（射程、视野等），
// 这里只补形态特有的规则。
::Flandre.verifyTarget <- function( _key, _user, _originTile, _targetTile )
{
	if (_targetTile == null || _originTile == null) return false;

	local spec = ::Flandre.skillSpec(_key);
	if (spec == null) return false;

	local shape = spec.Shape;

	try
	{
		local dist = _originTile.getDistanceTo(_targetTile);

		if (shape == "self_aoe")
		{
			return dist <= (("Radius" in spec) ? spec.Radius : 1);
		}

		local maxRange = ("Range" in spec) ? spec.Range : 1;
		if (dist > maxRange) return false;

		if (shape == "leap_aoe")
		{
			// 必须是空地，且高度差不超过 1（照搬大小姐的落点规则）
			if (!_targetTile.IsEmpty) return false;
			return ::Math.abs(_targetTile.Level - _originTile.Level) <= 1;
		}

		if (shape == "target")
		{
			// U.N.Owen：唯一真正指定单体的技能，必须点在敌人身上
			if (!_targetTile.IsOccupiedByActor) return false;
			local t = _targetTile.getEntity();
			return t != null && !t.isAlliedWith(_user);
		}

		// random_target / random_line / target_aoe：点哪都行，只要在射程内
		return true;
	}
	catch (e) { ::Flandre.log("verifyTarget error: " + e); }

	return false;
};

// ---- 可选范围高亮 ----
//
// 玩家把技能悬停到某格时显示会受影响的范围。随机系技能高亮的是「所有可能被选中的目标」，
// 让玩家知道自己在把骰子投进多大的池子里。
::Flandre.highlightTargets <- function( _skill, _key, _user, _targetTile )
{
	if (_user == null || _targetTile == null) return;

	local spec = ::Flandre.skillSpec(_key);
	if (spec == null) return;

	try
	{
		if (!_user.isPlacedOnMap()) return;

		local tiles = [];
		local shape = spec.Shape;

		if (shape == "leap_aoe")
		{
			tiles = ::Remilia.getTilesAround(_targetTile, ("Radius" in spec) ? spec.Radius : 1);
			tiles.push(_targetTile);
		}
		else if (shape == "target_aoe")
		{
			tiles = ::Remilia.getTilesAround(_targetTile, ("Radius" in spec) ? spec.Radius : 1);
			tiles.push(_targetTile);
		}
		else if (shape == "self_aoe")
		{
			tiles = ::Remilia.getTilesAround(_user.getTile(), ("Radius" in spec) ? spec.Radius : 1);
		}
		else
		{
			// 随机系（禁果 / 地狱犬之剪）与单体（U.N.Owen）**不额外高亮**。
			//
			// 【2026-07-28】第一版在这里把「所有候选目标」都刷成 AOE 图标，结果鼠标一动
			// 满屏乱闪，和原版技能手感不一致。原版的规矩是：选中技能时引擎按
			// MinRange/MaxRange + onVerifyTarget 自动把可选范围显示出来，
			// 只有真正的范围技才在悬停处再叠一层受影响区域。随机系没有「受影响区域」
			// 这个概念——它就是在整个可选范围里挑一个——所以这里什么都不画。
			return;
		}

		foreach( t in tiles )
		{
			try { ::Tactical.getHighlighter().addOverlayIcon(::Const.Tactical.Settings.AreaOfEffectIcon, t, t.Pos.X, t.Pos.Y); }
			catch (e3) {}
		}
	}
	catch (e) { ::Flandre.log("highlightTargets error: " + e); }
};

::Flandre.getSkillPhase <- function( _key )
{
	local spec = ::Flandre.skillSpec(_key);
	if (spec == null) return 0;
	return ("Phase" in spec) ? spec.Phase : 0;
};

::Flandre.getUsesLeft <- function( _user, _key )
{
	local spec = ::Flandre.skillSpec(_key);
	if (spec == null || !("MaxUses" in spec)) return 99;

	try
	{
		local id = "effects.flandre_un_owen_used";
		if (_user != null && _user.getSkills().hasSkill(id))
		{
			return _user.getSkills().getSkillByID(id).getRemaining();
		}
	}
	catch (e) {}

	return spec.MaxUses;
};

::Flandre.consumeUse <- function( _user, _key )
{
	local spec = ::Flandre.skillSpec(_key);
	if (spec == null || !("MaxUses" in spec)) return;

	try
	{
		local id = "effects.flandre_un_owen_used";
		if (_user.getSkills().hasSkill(id))
		{
			_user.getSkills().getSkillByID(id).addUse();
		}
		else
		{
			local e = ::new("scripts/skills/effects/flandre_un_owen_used_effect");
			e.addUse();
			_user.getSkills().add(e);
		}
	}
	catch (e) { ::Flandre.log("consumeUse error: " + e); }
};

// 可用性判定。未达阶段 / 未裸装 / 次数用尽都只是不可用，技能本身仍留在栏位上。
::Flandre.skillUsable <- function( _user, _key )
{
	if (_user == null) return false;

	try { if (::Flandre.getPhase() < ::Flandre.getSkillPhase(_key)) return false; } catch (e) { return false; }
	try { if (!::Flandre.isImpulseActive(_user)) return false; } catch (e) { return false; }

	local spec = ::Flandre.skillSpec(_key);
	if (spec != null && ("MaxUses" in spec))
	{
		if (::Flandre.getUsesLeft(_user, _key) <= 0) return false;
	}

	return true;
};

// 往已有的 tooltip 数组上追加芙兰技能的公共条目。
// _ret 是父类 getTooltip() 的结果，_user 允许为 null（背包界面里取不到 actor）。
::Flandre.appendSkillTooltip <- function( _ret, _key, _user, _const )
{
	local spec = ::Flandre.skillSpec(_key);
	if (spec == null) return _ret;

	local pos = _const.UI.Color.PositiveValue;
	local neg = _const.UI.Color.NegativeValue;

	// ---- 消耗 ----
	//
	// 【2026-07-28 补】原版基类 skill.getTooltip() **只返回标题 + 描述**，消耗行在
	// getDefaultTooltip() / getDefaultUtilityTooltip() 里靠 getCostString() 输出。
	// 七个技能调的都是裸的 this.skill.getTooltip()，所以面板上从来没显示过 AP 与疲劳。
	// 别的技能面板有伤害/破甲/流血一堆行，看不出来少了什么；折反射是唯一 Damage = 0 的，
	// 下面所有分支都被 if (spec.Damage > 0) 跳过，面板只剩标题和描述，被误认为「没有消耗」。
	// id 用 3 / 4，排在标题(1)、描述(2) 之后，与大小姐 16 个血术的排法一致。
	// 两个图标都在 §5.26 的已核实清单里（原版零引用的图标用了会是空白）。
	try
	{
		_ret.push({ id = 3, type = "text", icon = "ui/icons/action_points.png",
			text = "Costs [color=" + neg + "]" + spec.AP + "[/color] Action Points" });
		_ret.push({ id = 4, type = "text", icon = "ui/icons/fatigue.png",
			text = "Costs [color=" + neg + "]" + spec.Fatigue + "[/color] Fatigue" });
	}
	catch (eCost) { ::Flandre.log("appendSkillTooltip cost error: " + eCost); }

	try
	{
		if (spec.Damage > 0)
		{
			// 伤害显示成区间。getDamagePreview 已经把等级 / 属性溢出 / 阶段成长算进去了，
			// 所以面板上的数字就是当前状态下真实会掷出的两端。
			local rng = ::Flandre.getDamagePreview(_user, _key);
			local dmgText = rng.Min == rng.Max ? ("" + rng.Min) : (rng.Min + " - " + rng.Max);
			local hits = ("Hits" in spec) ? spec.Hits : 1;

			_ret.push({ id = 20, type = "text", icon = "ui/icons/regular_damage.png",
				text = hits > 1
					? ("Damage [color=" + pos + "]" + dmgText + "[/color] × " + hits + " hits")
					: ("Damage [color=" + pos + "]" + dmgText + "[/color]") });

			local statName = ::Flandre.isSkillRanged(_key) ? "Ranged Skill" : "Melee Skill";
			_ret.push({ id = 27, type = "text", icon = "ui/icons/special.png",
				text = "Damage scaling: level, " + statName + " overflow, Initiative overflow; Phase Two damage increases by [color=" + pos + "]"
					+ ::Flandre.pct(::Flandre.Config.PhaseTwoDamageMult) + "%[/color]" });
		}

		// 破甲 / 穿甲
		if (spec.Damage > 0)
		{
			local armorPct = ::Flandre.pctOf(::Flandre.getArmorMult(_key));
			local directPct = ::Flandre.pctOf(::Flandre.getDirectMult(_key));

			_ret.push({ id = 24, type = "text", icon = "ui/icons/armor_damage.png",
				text = "Armor Damage [color=" + (armorPct > 0 ? pos : neg) + "]" + armorPct + "%[/color]"
					+ " (damage dealt to armor)" });

			_ret.push({ id = 26, type = "text", icon = "ui/icons/direct_damage.png",
				text = "Armor Penetration [color=" + (directPct > 0 ? pos : neg) + "]" + directPct + "%[/color]"
					+ " (damage that bypasses armor)" });
		}

		// 命中判定方式
		if (spec.Damage > 0)
		{
			if (::Flandre.skillAlwaysHits(_key))
			{
				_ret.push({ id = 25, type = "text", icon = "ui/icons/melee_skill.png",
					text = "[color=" + pos + "]Always hits[/color]; no hit chance roll" });
			}
			else
			{
				local hitBonus = ::Flandre.getBloodArtHitChanceBonus(_key);
				local hitText = "Uses [color=" + pos + "]" + (::Flandre.isSkillRanged(_key) ? "Ranged" : "Melee")
					+ " Skill[/color] for the hit chance roll";
				if (hitBonus > 0)
				{
					hitText = hitText + ", Blood Art hits [color=" + pos + "]+" + hitBonus + "%[/color]";
				}

				_ret.push({ id = 25, type = "text", icon = "ui/icons/melee_skill.png", text = hitText });
			}
		}

		if (("Bleed" in spec) && spec.Bleed > 0)
		{
			// 只写流血本身。「双倍流血 / 双倍致残」是禁忌的毁灭冲动带来的，
			// 统一在那个状态面板里说明一次，不在每个技能上重复。
			// 注意：原版没有 ui/icons/bleeding.png 这个资源（全库零引用），用它图标会是空白。
			_ret.push({ id = 21, type = "text", icon = "ui/icons/health.png",
				text = "Bleeding [color=" + neg + "]" + spec.Bleed + "[/color] per turn for [color=" + neg + "]"
					+ ::Flandre.Config.BleedTurns + "[/color] turns" });
		}

		if (("HitsAllies" in spec) && spec.HitsAllies)
		{
			_ret.push({ id = 22, type = "text", icon = "ui/tooltips/warning.png",
				text = "[color=" + neg + "]Can harm allies[/color]" });
		}

		if (("MaxUses" in spec) && _user != null)
		{
			_ret.push({ id = 23, type = "text", icon = "ui/icons/special.png",
				text = "Uses remaining this battle: [color=" + pos + "]" + ::Flandre.getUsesLeft(_user, _key) + " / " + spec.MaxUses + "[/color] uses" });
		}

		// 不可用时说明原因，否则玩家看到灰按钮不知道为什么
		if (::Flandre.getPhase() < ::Flandre.getSkillPhase(_key))
		{
			_ret.push({ id = 30, type = "text", icon = "ui/tooltips/warning.png",
				text = "[color=" + neg + "]Requires Phase Two (kill " + ::Flandre.Config.PhaseTwoKills + " enemies this battle)[/color]" });
		}

		if (_user != null && !::Flandre.isImpulseActive(_user))
		{
			_ret.push({ id = 31, type = "text", icon = "ui/tooltips/warning.png",
				text = "[color=" + neg + "]Requires Forbidden Destruction Impulse: remove all armor and weapons[/color]" });
		}
	}
	catch (e) { ::Flandre.log("appendSkillTooltip error: " + e); }

	return _ret;
};

// 施放后的公共收尾：扣次数 + 追击。
::Flandre.afterSkillUse <- function( _user, _key, _isAttack, _fn )
{
	local spec = ::Flandre.skillSpec(_key);
	if (spec != null && ("MaxUses" in spec)) ::Flandre.consumeUse(_user, _key);

	if (!_isAttack) return;

	// 追击：canFollowUp 内部已拦掉「追击中」「反击中」，不会递归
	try { ::Flandre.doFollowUp(_user, _fn); } catch (e) {}
};

::Flandre.log("skill_base loaded");
