// 芙兰朵露的战斗公共函数：伤害结算、流血、致残、吸血、随机选目标。
//
// 与大小姐的 arts.nut 平行但完全独立。核心差异：
//   - 全技能触发流血与致残，且致残判定翻倍（InjuryThresholdMult 越低越易致残）
//   - 多个技能会命中友军
//   - 吸血按裸装 / 濒死反应两档

// ---- 伤害成长 ----
//
// 照搬大小姐 arts.nut 的三条通道，数值独立（配置在 ::Flandre.Config）：
//   1. 等级倍率：1-10 级全额，11-19 半额，20-50 四分之一，51+ 八分之一
//   2. 属性溢出：近战/远程技能超过阈值后每 N 点转 1%，有上限
//   3. 主动值溢出：超过阈值后每 N 点转 1 点固定伤害，有上限
// 另加阶段倍率：二阶段 ×1.15。

::Flandre.getActorLevel <- function( _actor )
{
	try { return _actor.getLevel(); }
	catch (e) { return 1; }
};

::Flandre.getLevelMult <- function( _actor )
{
	local level = ::Flandre.getActorLevel(_actor);
	if (level <= 1) return 1.0;

	local rate = ::Flandre.Config.DamageLevelRate;
	local fullSteps    = ::Math.max(0, ::Math.min(level - 1, 10));
	local halfSteps    = ::Math.max(0, ::Math.min(level - 11, 9));
	local quarterSteps = ::Math.max(0, ::Math.min(level - 20, 31));
	local eighthSteps  = ::Math.max(0, level - 51);

	return 1.0
		+ fullSteps * rate
		+ halfSteps * rate * 0.5
		+ quarterSteps * rate * 0.25
		+ eighthSteps * rate * 0.125;
};

// 技能按远程还是近战取值。Ranged = true 的用远程技能。
::Flandre.getScalingStat <- function( _actor, _key )
{
	try
	{
		local spec = ::Flandre.skillSpec(_key);
		local p = _actor.getCurrentProperties();
		if (spec != null && ("Ranged" in spec) && spec.Ranged)
		{
			return p.RangedSkill;
		}
		return p.MeleeSkill;
	}
	catch (e) {}

	return 0;
};

::Flandre.getStatDamageMult <- function( _actor, _key )
{
	local c = ::Flandre.Config;
	local stat = ::Flandre.getScalingStat(_actor, _key);
	local overflow = stat - c.StatOverflowThreshold;
	if (overflow <= 0) return 1.0;

	local pct = ::Math.floor(overflow / c.StatOverflowPerPercent);
	if (pct > c.StatOverflowMaxPercent) pct = c.StatOverflowMaxPercent;

	return 1.0 + pct * 0.01;
};

::Flandre.getInitiativeDamageBonus <- function( _actor )
{
	local c = ::Flandre.Config;

	try
	{
		local init = _actor.getCurrentProperties().Initiative;
		local overflow = init - c.InitiativeThreshold;
		if (overflow <= 0) return 0;

		local bonus = ::Math.floor(overflow / c.InitiativePerDamage);
		return bonus > c.InitiativeMaxDamage ? c.InitiativeMaxDamage : bonus;
	}
	catch (e) {}

	return 0;
};

::Flandre.getPhaseDamageMult <- function()
{
	try
	{
		if (::Flandre.getPhase() >= ::Flandre.Phase.Two) return ::Flandre.Config.PhaseTwoDamageMult;
	}
	catch (e) {}

	return 1.0;
};

::Flandre.getTotalDamageMult <- function( _actor, _key )
{
	return ::Flandre.getLevelMult(_actor)
		* ::Flandre.getStatDamageMult(_actor, _key)
		* ::Flandre.getPhaseDamageMult();
};

// 基准伤害（不 roll，用于 tooltip 预览的两端）
::Flandre.scaleDamage <- function( _actor, _base, _key )
{
	local amount = _base + ::Flandre.getInitiativeDamageBonus(_actor);
	amount = amount * ::Flandre.getTotalDamageMult(_actor, _key);
	return ::Math.floor(amount);
};

// 实际施放时掷一次伤害。U.N.Owen 没有区间，退化为定值。
::Flandre.rollDamage <- function( _actor, _key )
{
	local spec = ::Flandre.skillSpec(_key);
	if (spec == null) return 0;

	local lo = ("DamageMin" in spec) ? spec.DamageMin : spec.Damage;
	local hi = ("DamageMax" in spec) ? spec.DamageMax : spec.Damage;
	if (hi < lo) { local t = lo; lo = hi; hi = t; }

	local rolled = lo == hi ? lo : ::Math.rand(lo, hi);
	return ::Flandre.scaleDamage(_actor, rolled, _key);
};

// tooltip 用的区间预览
::Flandre.getDamagePreview <- function( _actor, _key )
{
	local spec = ::Flandre.skillSpec(_key);
	if (spec == null) return { Min = 0, Max = 0 };

	local lo = ("DamageMin" in spec) ? spec.DamageMin : spec.Damage;
	local hi = ("DamageMax" in spec) ? spec.DamageMax : spec.Damage;

	if (_actor == null) return { Min = lo, Max = hi };

	lo = ::Flandre.scaleDamage(_actor, lo, _key);
	hi = ::Flandre.scaleDamage(_actor, hi, _key);
	if (hi < lo) { local t = lo; lo = hi; hi = t; }

	return { Min = lo, Max = hi };
};

// ---- 破甲 / 穿甲 ----
::Flandre.getArmorMult <- function( _key )
{
	local spec = ::Flandre.skillSpec(_key);
	try { if (spec != null && ("ArmorMult" in spec)) return spec.ArmorMult; } catch (e) {}
	return ::Flandre.Config.DefaultArmorMult;
};

::Flandre.getDirectMult <- function( _key )
{
	local spec = ::Flandre.skillSpec(_key);
	try { if (spec != null && ("DirectMult" in spec)) return spec.DirectMult; } catch (e) {}
	return ::Flandre.Config.DefaultDirectMult;
};

::Flandre.isSkillRanged <- function( _key )
{
	local spec = ::Flandre.skillSpec(_key);
	try { if (spec != null && ("Ranged" in spec)) return spec.Ranged; } catch (e) {}
	return false;
};

::Flandre.skillAlwaysHits <- function( _key )
{
	local spec = ::Flandre.skillSpec(_key);
	try { if (spec != null && ("AlwaysHits" in spec)) return spec.AlwaysHits; } catch (e) {}
	return false;
};

::Flandre.getBloodArtHitChanceBonus <- function( _key )
{
	if (_key == null || _key == "BloodBat" || _key == "UNOwen")
	{
		return 0;
	}

	local spec = ::Flandre.skillSpec(_key);
	if (spec == null)
	{
		return 0;
	}

	try { if (("AlwaysHits" in spec) && spec.AlwaysHits) return 0; } catch (e) {}
	try { if (!("Damage" in spec) || spec.Damage <= 0) return 0; } catch (e2) { return 0; }

	return ::Flandre.Config.BloodArtHitChanceBonus;
};

// ---- 吸血倍率 ----
//
// 非裸装 = 0；裸装 = 50%；裸装 + 濒死反应 = 100%。
// 只对芙兰自己的专属技能生效，用游戏内武器的普通攻击任何状态下都不吸血。
::Flandre.getLifestealRate <- function( _actor )
{
	if (!::Flandre.isImpulseActive(_actor))
	{
		return 0.0;
	}

	if (::Flandre.hasReaction(_actor))
	{
		return ::Flandre.Config.ReactionLifesteal;
	}

	return ::Flandre.Config.ImpulseLifesteal;
};

::Flandre.healFromDamage <- function( _user, _healthDamage )
{
	if (_user == null || _healthDamage <= 0) return;

	local rate = ::Flandre.getLifestealRate(_user);
	if (rate <= 0.0) return;

	try
	{
		local heal = ::Math.ceil(_healthDamage * rate);
		if (heal <= 0) return;

		local before = _user.getHitpoints();
		_user.setHitpoints(::Math.min(_user.getHitpointsMax(), before + heal));

		local gained = _user.getHitpoints() - before;
		try { ::Remilia.logLifesteal(_user, gained); } catch (lg) {}
	}
	catch (e) { ::Flandre.log("healFromDamage error: " + e); }
};

// ---- 流血 ----
// 直接复用大小姐已经调稳的通用流血效果，只是数值翻倍。
::Flandre.applyBleed <- function( _target, _source, _damage, _turns = null )
{
	if (_target == null || _source == null || _damage <= 0) return;

	local turns = _turns == null ? ::Flandre.Config.BleedTurns : _turns;

	try
	{
		if (_target.getCurrentProperties().IsImmuneToBleeding) return;
	}
	catch (e) {}

	try
	{
		local skills = _target.getSkills();
		local id = "effects.remilia_bleed";

		if (skills.hasSkill(id))
		{
			local effect = skills.getSkillByID(id);
			effect.setStats(_damage, turns);
			effect.setSource(_source);
		}
		else
		{
			local effect = ::new(::Remilia.Config.BleedScript);
			effect.setStats(_damage, turns);
			effect.setSource(_source);
			skills.add(effect);
		}

		try { ::Remilia.logBleedApplied(_target, _damage, turns); } catch (lg) {}
	}
	catch (e) { ::Flandre.log("applyBleed error: " + e); }
};

// ---- 伤害结算 ----
//
// _injuryMult：致残阈值倍率。越低越容易致残。
//   Config.InjuryThresholdMult (0.5) = 常规两倍致残率
//   Config.InjuryThresholdMultGuaranteed = U.N.Owen 的必定致残
// _key：技能键，用来查破甲/穿甲倍率与命中判定方式。为 null 时用默认值。
//
// 【2026-07-28】这里现在会**先做命中判定**（U.N.Owen 除外）。之前所有技能必定命中，
// 战斗记录里也只有引擎自己那行伤害，没有几率和掷骰。未命中直接返回 0，不结算伤害也不上流血。
//
// 返回实际造成的生命伤害，供吸血使用。
::Flandre.dealDamage <- function( _user, _target, _damage, _skill, _injuryMult = null, _bleed = null, _key = null )
{
	if (_target == null || _user == null) return 0;

	local dealt = 0;

	try
	{
		if (!_target.isAlive() || _target.isDying()) return 0;
	}
	catch (e) { return 0; }

	// ---- 命中判定 ----
	local alwaysHits = _key == null ? false : ::Flandre.skillAlwaysHits(_key);
	local isRanged   = _key == null ? false : ::Flandre.isSkillRanged(_key);
	local hitBonus   = _key == null ? 0 : ::Flandre.getBloodArtHitChanceBonus(_key);

	if (!::Remilia.rollAttack(_user, _target, _skill, isRanged, alwaysHits, hitBonus))
	{
		return 0;
	}

	try
	{
		local hpBefore = 0;
		local armorBefore = 0;
		try { hpBefore = _target.getHitpoints(); } catch (e) {}
		try { armorBefore = _target.getArmor(::Const.BodyPart.Head) + _target.getArmor(::Const.BodyPart.Body); } catch (e) {}

		local damage = ::Math.floor(_damage);
		local armorMult  = _key == null ? ::Flandre.Config.DefaultArmorMult  : ::Flandre.getArmorMult(_key);
		local directMult = _key == null ? ::Flandre.Config.DefaultDirectMult : ::Flandre.getDirectMult(_key);

		// 打头判定：与原版同一套概率与倍率（防御方 HitChance / DamageAgainstMult）。
		// 之前写死 Body，等于永远不爆头、也永远不损坏头盔。
		local part = ::Remilia.rollBodyPart(_target);
		if (part.BodyPart == ::Const.BodyPart.Head) ::Remilia.logHeadHit(_user, _target);

		local hitInfo = clone ::Const.Tactical.HitInfo;
		hitInfo.DamageRegular = damage;
		hitInfo.DamageArmor = ::Math.floor(damage * armorMult);
		hitInfo.DamageDirect = directMult;
		hitInfo.BodyPart = part.BodyPart;
		hitInfo.BodyDamageMult = part.DamageMult;
		hitInfo.FatalityChanceMult = 1.0;

		// 致残：全技能都挂，阈值倍率决定难易。Injuries 为 null 时引擎完全跳过致残判定。
		// 打头要用头部致残表，否则会在头上挂出"abdominal tear"这种不合理的伤。
		try
		{
			hitInfo.Injuries = part.BodyPart == ::Const.BodyPart.Head
				? ::Const.Injury.CuttingHead
				: ::Const.Injury.CuttingBody;
		}
		catch (e) { try { hitInfo.Injuries = ::Const.Injury.CuttingBody; } catch (e2) {} }
		hitInfo.InjuryThresholdMult = _injuryMult == null ? ::Flandre.Config.InjuryThresholdMult : _injuryMult;

		try { _skill.getContainer().onBeforeTargetHit(_skill, _target, hitInfo); } catch (e) {}

		_target.onDamageReceived(_user, _skill, hitInfo);

		local armorLost = 0;
		try
		{
			local hpAfter = _target.getHitpoints();
			dealt = ::Math.max(0, hpBefore - hpAfter);
			local armorAfter = _target.getArmor(::Const.BodyPart.Head) + _target.getArmor(::Const.BodyPart.Body);
			armorLost = ::Math.max(0, armorBefore - armorAfter);
		}
		catch (e) {}

		try { ::Remilia.logDamageDetail(_user, _target, dealt, armorLost, directMult >= 1.0); } catch (e) {}

		try
		{
			if (_user.isAlive() && !_user.isDying())
			{
				_skill.getContainer().onTargetHit(_skill, _target, hitInfo.BodyPart,
					hitInfo.DamageInflictedHitpoints, hitInfo.DamageInflictedArmor);
			}
		}
		catch (e) {}

		// 流血
		local bleed = _bleed == null ? ::Flandre.Config.BleedDamage : _bleed;
		if (bleed > 0)
		{
			try
			{
				if (_target.isAlive() && !_target.isDying() && _target.isPlacedOnMap())
				{
					::Flandre.applyBleed(_target, _user, bleed);
				}
			}
			catch (e) {}
		}
	}
	catch (e) { ::Flandre.log("dealDamage error: " + e); }

	return dealt;
};

// 一次完整的「打一下并吸血」。所有技能都走这里，保证吸血规则只有一处实现。
::Flandre.strike <- function( _user, _target, _damage, _skill, _injuryMult = null, _bleed = null, _key = null )
{
	local dealt = ::Flandre.dealDamage(_user, _target, _damage, _skill, _injuryMult, _bleed, _key);
	::Flandre.healFromDamage(_user, dealt);
	return dealt;
};

// ---- 目标选取 ----

// Tactical.Entities can expose another wrapper for the casting actor. Compare IDs as well as
// object identity so AOE enumeration can never select the caster as a damage target.
::Flandre.isSameActor <- function( _first, _second )
{
	if (_first == null || _second == null) return false;
	if (_first == _second) return true;

	try { return _first.getID() == _second.getID(); }
	catch (e) {}
	return false;
};

// 范围内的全部存活单位。_includeAllies 为 true 时把友军也算进去（芙兰多个技能会误伤）。
::Flandre.collectTargets <- function( _user, _range, _includeAllies )
{
	local out = [];
	if (_user == null) return out;

	try
	{
		local myTile = _user.getTile();
		local myFaction = _user.getFaction();

		foreach( instances in ::Tactical.Entities.getAllInstances() )
		{
			foreach( e in instances )
			{
				try
				{
					if (e == null || ::Flandre.isSameActor(e, _user)) continue;
					if (!e.isAlive() || e.isDying() || !e.isPlacedOnMap()) continue;
					if (myTile.getDistanceTo(e.getTile()) > _range) continue;
					if (!_includeAllies && e.getFaction() == myFaction) continue;
					out.push(e);
				}
				catch (e2) {}
			}
		}
	}
	catch (e) { ::Flandre.log("collectTargets error: " + e); }

	return out;
};

// 随机挑一个。玩家不能选目标，这是芙兰「破坏不可控」手感的来源。
::Flandre.pickRandomTarget <- function( _user, _range, _includeAllies )
{
	local candidates = ::Flandre.collectTargets(_user, _range, _includeAllies);
	if (candidates.len() == 0) return null;

	try { return candidates[::Math.rand(0, candidates.len() - 1)]; }
	catch (e) { return candidates[0]; }
};

// 地狱犬之剪：目标 + 其正后方一格（从施术者看过去的延长线）。
::Flandre.getLineTargets <- function( _user, _target, _length )
{
	local out = [];
	if (_user == null || _target == null) return out;

	out.push(_target);
	if (_length <= 1) return out;

	try
	{
		local from = _user.getTile();
		local at = _target.getTile();
		local dir = from.getDirectionTo(at);
		local cur = at;

		for( local i = 1; i < _length; i = ++i )
		{
			if (!cur.hasNextTile(dir)) break;
			cur = cur.getNextTile(dir);
			if (!cur.IsOccupiedByActor) continue;

			local e = cur.getEntity();
			try
			{
				if (e != null && e.isAlive() && !e.isDying()) out.push(e);
			}
			catch (e2) {}
		}
	}
	catch (e) { ::Flandre.log("getLineTargets error: " + e); }

	return out;
};

::Flandre.log("combat loaded");
