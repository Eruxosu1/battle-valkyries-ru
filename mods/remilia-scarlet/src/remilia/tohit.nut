// 命中判定与战斗记录 —— 姐妹两人共用。
//
// 【为什么要有这个文件 2026-07-28】
// 两人的技能都不走原版 skill.attackEntity()：她们用自定义伤害，直接构造 HitInfo 调
// onDamageReceived。代价是把原版 attackEntity 里做的事情全都跳过了——命中率计算、掷骰、
// 以及「XX 使用 YY 命中了 ZZ (几率:65，掷出:42)」这条战斗记录。
// 结果就是所有专属技能都必定命中，战斗记录里也只有一行光秃秃的「使用 XX 命中 YY」。
//
// 这里把原版 skill.nut::attackEntity() 的命中率公式原样复刻一遍，
// 让技能能够真正 miss，并输出与原版完全一致的日志格式。
//
// 例外：神枪「冈格尼尔」与 U.N.Owen 保持必定命中（各自 spec 里标记）。
//
// 复刻自原版 scripts/skills/skill.nut 的 attackEntity()，字段名与顺序都对齐，
// 方便以后对照原版更新。原版里算了 shieldBonus 却没往 toHit 上加（防御值本身已含盾），
// 这里同样不加，保持一致。

::Remilia.computeToHit <- function( _user, _target, _skill, _isRanged, _toHitBonus = 0 )
{
	local toHit = 50;

	try
	{
		local properties = _user.getSkills().buildPropertiesForUse(_skill, _target);
		local defenderProperties = _target.getSkills().buildPropertiesForDefense(_user, _skill);
		local defense = _target.getDefense(_user, _skill, defenderProperties);

		local skill = _isRanged
			? properties.RangedSkill * properties.RangedSkillMult
			: properties.MeleeSkill * properties.MeleeSkillMult;

		toHit = skill - defense;

		// 远程：每格距离的命中修正
		if (_isRanged)
		{
			local dist = _user.getTile().getDistanceTo(_target.getTile());
			local minRange = 1;
			try { minRange = _skill.m.MinRange; } catch (e1) {}
			toHit = toHit + (dist - minRange)
				* properties.HitChanceAdditionalWithEachTile
				* properties.HitChanceWithEachTileMult;
		}

		// 高低差
		local levelDifference = _target.getTile().Level - _user.getTile().Level;
		if (levelDifference < 0)
		{
			toHit = toHit + ::Const.Combat.LevelDifferenceToHitBonus;
		}
		else
		{
			toHit = toHit + ::Const.Combat.LevelDifferenceToHitMalus * levelDifference;
		}

		toHit = toHit * properties.TotalAttackToHitMult;
		toHit = toHit + ::Math.max(0, 100 - toHit) * (1.0 - defenderProperties.TotalDefenseToHitMult);

		if (_toHitBonus != 0)
		{
			toHit = toHit + _toHitBonus;
		}

		// 原版的钳制条件：防御或技能被压到 -100 以下时（必中/必闪的特殊状态）不钳
		if (defense > -100 && skill > -100)
		{
			toHit = ::Math.max(5, ::Math.min(95, toHit));
		}
	}
	catch (e)
	{
		::Remilia.log("computeToHit error: " + e);
		return 50;
	}

	return toHit;
};

::Remilia.playMissSound <- function( _target, _isRanged )
{
	try
	{
		local sounds = _isRanged ? ::Remilia.Config.MissSoundRanged : ::Remilia.Config.MissSoundMelee;
		if (sounds != null && sounds.len() > 0)
		{
			::Sound.play(sounds[::Math.rand(0, sounds.len() - 1)], ::Const.Sound.Volume.Skill, _target.getPos());
		}
	}
	catch (e) {}
};

// 掷骰 + 写战斗记录。返回 true 表示命中。
// _alwaysHits 为 true 时跳过判定，日志走原版的「不带几率」格式。
// _toHitBonus 是可选的平面命中加值，给芙兰血术这种自定义命中修正使用。
::Remilia.rollAttack <- function( _user, _target, _skill, _isRanged, _alwaysHits = false, _toHitBonus = 0 )
{
	if (_user == null || _target == null) return false;

	local visible = false;
	try { visible = !_user.isHiddenToPlayer() && !_target.isHiddenToPlayer(); } catch (e) {}

	try { _target.onAttacked(_user); } catch (e) {}

	local name = "";
	try { name = _skill.getName(); } catch (e) { name = "Skill"; }

	if (_alwaysHits)
	{
		if (visible)
		{
			try
			{
				::Tactical.EventLog.log_newline();
				::Tactical.EventLog.logEx(::Const.UI.getColorizedEntityName(_user)
					+ "use" + name + "hit" + ::Const.UI.getColorizedEntityName(_target));
			}
			catch (e) {}
		}
		return true;
	}

	local toHit = ::Remilia.computeToHit(_user, _target, _skill, _isRanged, _toHitBonus);
	local shown = ::Math.floor(::Math.min(95, ::Math.max(5, toHit)));
	local rolled = ::Math.rand(1, 100);

	// 原版在「新手」难度下给玩家 5 点掷骰补正，这里照抄，否则同一把武器手感会不一致
	try
	{
		if (("Assets" in ::World) && ::World.Assets != null && ::World.Assets.getCombatDifficulty() == 0)
		{
			if (_user.isPlayerControlled()) rolled = ::Math.max(1, rolled - 5);
			else if (_target.isPlayerControlled()) rolled = ::Math.min(100, rolled + 5);
		}
	}
	catch (e) {}

	local isHit = rolled <= toHit;

	if (visible)
	{
		try
		{
			::Tactical.EventLog.log_newline();
			::Tactical.EventLog.logEx(::Const.UI.getColorizedEntityName(_user)
				+ "use" + name + (isHit ? "and hit" : "but missed")
				+ ::Const.UI.getColorizedEntityName(_target)
				+ "(probability:" + shown + ", throw:" + rolled + ")");
		}
		catch (e) {}

		if (!isHit)
		{
			::Remilia.playMissSound(_target, _isRanged);
		}
	}

	return isHit;
};

// ---- 打头判定 ----
//
// 原版 skill.nut::onScheduledTargetHit 里是这么掷的：
//
//   local partHit = this.Math.rand(1, 100);
//   if (partHit <= _info.Properties.getHitchance(Const.BodyPart.Head)) bodyPart = Head;
//   else bodyPart = Body;
//   bodyPartDamageMult *= _info.Properties.DamageAgainstMult[bodyPart];
//
// 概率来自**防御方**的 Properties：默认 HitChance = [75, 25]（身体 75%、头 25%），
// 头部伤害倍率 DamageAgainstMult = [1.0, 1.5]。头盔挡的是 Armor[Head]，
// 所以打头会消耗头盔而不是身甲。
//
// 我们的技能之前一律写死 BodyPart = Body，等于永远不爆头、也永远不损坏头盔。
// 这个函数把这一段补回来，两姐妹共用。
//
// 返回 { BodyPart = ..., DamageMult = ... }。
::Remilia.rollBodyPart <- function( _target )
{
	local out = { BodyPart = ::Const.BodyPart.Body, DamageMult = 1.0 };

	try
	{
		local p = _target.getCurrentProperties();
		local headChance = p.getHitchance(::Const.BodyPart.Head);

		if (::Math.rand(1, 100) <= headChance)
		{
			out.BodyPart = ::Const.BodyPart.Head;
		}

		out.DamageMult = p.DamageAgainstMult[out.BodyPart];
	}
	catch (e) { ::Remilia.log("rollBodyPart error: " + e); }

	return out;
};

// 打头时在战斗记录里点一下，否则玩家只看到伤害忽高忽低不知道为什么
::Remilia.logHeadHit <- function( _user, _target )
{
	try
	{
		if (_user.isHiddenToPlayer() || _target.isHiddenToPlayer()) return;
		::Tactical.EventLog.logEx("hit" + ::Const.UI.getColorizedEntityName(_target) + "The [b]head[/b]");
	}
	catch (e) {}
};

// 命中之后的伤害明细。原版由引擎自己打，我们走自定义 HitInfo 所以要手动补。
// _hp / _armor 是实际造成的生命 / 护甲伤害。
::Remilia.logDamageDetail <- function( _user, _target, _hp, _armor, _ignoredArmor )
{
	try
	{
		if (_user.isHiddenToPlayer() || _target.isHiddenToPlayer()) return;

		local parts = "";
		if (_armor > 0)
		{
			parts = "Armor damaged [color=" + ::Const.UI.Color.NegativeValue + "]" + _armor + "[/color] points";
		}
		if (_hp > 0)
		{
			if (parts != "") parts += "，";
			parts += "loss of life [color=" + ::Const.UI.Color.NegativeValue + "]" + _hp + "[/color] points";
			if (_ignoredArmor) parts += "(Ignore armor)";
		}

		if (parts == "") parts = "no harm done";

		::Tactical.EventLog.logEx(::Const.UI.getColorizedEntityName(_target) + " " + parts);
	}
	catch (e) {}
};

// 流血 / 致残 / 吸血的补充说明，各自单独一行，与原版风格一致。
::Remilia.logBleedApplied <- function( _target, _damagePerTurn, _turns )
{
	try
	{
		if (_target.isHiddenToPlayer()) return;
		::Tactical.EventLog.logEx(::Const.UI.getColorizedEntityName(_target)
			+ "StartBleeding: Each round [color=" + ::Const.UI.Color.NegativeValue + "]" + _damagePerTurn
			+ "[/color] points, lasting [color=" + ::Const.UI.Color.NegativeValue + "]" + _turns + "[/color] turns");
	}
	catch (e) {}
};

::Remilia.logLifesteal <- function( _user, _healed )
{
	try
	{
		if (_healed <= 0 || _user.isHiddenToPlayer()) return;
		::Tactical.EventLog.logEx(::Const.UI.getColorizedEntityName(_user)
			+ "Absorbed [color=" + ::Const.UI.Color.PositiveValue + "]" + _healed + "[/color] Hitpoints");
	}
	catch (e) {}
};

// 血术面板上的「命中判定方式」一行。十六个 remilia_*_skill.nut 都调它，
// 所以文案只在这里维护一处。
::Remilia.appendArtHitTooltip <- function( _ret, _skill, _const )
{
	try
	{
		if (::Remilia.artAlwaysHits(_skill))
		{
			_ret.push({ id = 13, type = "text", icon = "ui/icons/melee_skill.png",
				text = "[color=" + _const.UI.Color.PositiveValue + "]Always hits[/color]; no hit chance roll" });
		}
		else
		{
			_ret.push({ id = 13, type = "text", icon = "ui/icons/melee_skill.png",
				text = "Uses [color=" + _const.UI.Color.PositiveValue + "]"
					+ (::Remilia.isArtRanged(_skill) ? "Ranged" : "Melee")
					+ " Skill[/color] for the hit chance roll" });
		}
	}
	catch (e) {}

	return _ret;
};

::Remilia.log("to-hit / combat log helpers loaded");
