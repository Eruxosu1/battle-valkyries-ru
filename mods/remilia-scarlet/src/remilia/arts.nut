// Shared logic for all Blood Arts, so each art script stays thin. Handles the auto-scale blood
// cost (spend the pool clamped to [min,max]; pay any shortfall from the caster's HP), the damage
// formula, guaranteed custom damage (via the same HitInfo + onDamageReceived path the bleed uses),
// and target selection around the caster.

// Rank bonus to Art damage: max(0, ArtRankBonusBase - KindredRank).
::Remilia.getArtRankBonus <- function( _user )
{
	local bonus = ::Remilia.Config.ArtRankBonusBase - ::Remilia.getKindredRank(_user);
	return bonus < 0 ? 0 : bonus;
};

::Remilia.getArtPhaseForKey <- function( _artKey )
{
	if (_artKey == "BloodBat" || _artKey == "BloodRiver" || _artKey == "ForeverScarlet")
	{
		return ::Remilia.Phase.New;
	}

	if (_artKey == "RedMoonArrival" || _artKey == "Gungnir" || _artKey == "NightlessCastle")
	{
		return ::Remilia.Phase.Red;
	}

	return ::Remilia.Phase.Young;
};

::Remilia.getActorLevel <- function( _user )
{
	if (_user == null) return 1;
	try { return _user.getLevel(); } catch (e) {}
	try { return _user.m.Level; } catch (e) {}
	return 1;
};

::Remilia.getArtLevelRate <- function( _phase )
{
	if (_phase >= ::Remilia.Phase.Red) return ::Remilia.Config.RemiliaLevelBonusRed;
	if (_phase >= ::Remilia.Phase.New) return ::Remilia.Config.RemiliaLevelBonusNew;
	return ::Remilia.Config.RemiliaLevelBonusYoung;
};

::Remilia.getArtLevelMult <- function( _user, _phase )
{
	local level = ::Remilia.getActorLevel(_user);
	if (level <= 1) return 1.0;

	local rate = ::Remilia.getArtLevelRate(_phase);
	local fullSteps = ::Math.max(0, ::Math.min(level - 1, 10));
	local halfSteps = ::Math.max(0, ::Math.min(level - 11, 9));
	local quarterSteps = ::Math.max(0, ::Math.min(level - 20, 31));
	local eighthSteps = ::Math.max(0, level - 51);

	return 1.0
		+ fullSteps * rate
		+ halfSteps * rate * 0.5
		+ quarterSteps * rate * 0.25
		+ eighthSteps * rate * 0.125;
};

::Remilia.getCurrentMeleeSkill <- function( _user )
{
	if (_user == null) return 0;
	try { return _user.getCurrentProperties().getMeleeSkill(); } catch (e) {}
	try { return _user.getCurrentProperties().MeleeSkill; } catch (e) {}
	return 0;
};

::Remilia.getCurrentRangedSkill <- function( _user )
{
	if (_user == null) return 0;
	try { return _user.getCurrentProperties().getRangedSkill(); } catch (e) {}
	try { return _user.getCurrentProperties().RangedSkill; } catch (e) {}
	return 0;
};

::Remilia.getCurrentInitiative <- function( _user )
{
	if (_user == null) return 0;
	try { return _user.getInitiative(); } catch (e) {}
	try { return _user.getCurrentProperties().getInitiative(); } catch (e) {}
	try { return _user.getCurrentProperties().Initiative; } catch (e) {}
	return 0;
};

::Remilia.getArtScalingStat <- function( _user, _artKey )
{
	if (_artKey == "Gungnir") return 0;

	if (_artKey == "BloodBat" || _artKey == "RedMoonArrival" || _artKey == "NightlessCastle" || _artKey == "Hunting")
	{
		return ::Remilia.getCurrentInitiative(_user);
	}

	if (_artKey == "VampireSting" || _artKey == "Slash" || _artKey == "Sanguine")
	{
		return ::Remilia.getCurrentMeleeSkill(_user);
	}

	if (_artKey == "BloodMark" || _artKey == "BloodRiver" || _artKey == "ForeverScarlet" || _artKey == "Impaled" || _artKey == "Ecstasy")
	{
		return ::Remilia.getCurrentRangedSkill(_user);
	}

	local melee = ::Remilia.getCurrentMeleeSkill(_user);
	local ranged = ::Remilia.getCurrentRangedSkill(_user);
	return melee > ranged ? melee : ranged;
};

::Remilia.getArtStatDamageMult <- function( _user, _artKey )
{
	local stat = ::Remilia.getArtScalingStat(_user, _artKey);
	local overflow = stat - ::Remilia.Config.ArtStatOverflowThreshold;
	if (overflow <= 0) return 1.0;

	local pct = ::Math.floor(overflow / ::Remilia.Config.ArtStatOverflowPerPercent);
	if (pct > ::Remilia.Config.ArtStatOverflowMaxPercent)
	{
		pct = ::Remilia.Config.ArtStatOverflowMaxPercent;
	}

	return 1.0 + pct * 0.01;
};

::Remilia.getArtPhaseDamageMult <- function( _user, _phase )
{
	if (!::Remilia.isGraceActive(_user)) return 1.0;

	if (_phase >= ::Remilia.Phase.Red) return ::Remilia.Config.RedMoonArtDamageMult;
	if (_phase >= ::Remilia.Phase.New) return ::Remilia.Config.NewMoonArtDamageMult;
	return 1.0;
};

// Spend blood for an Art. Consumes the pool clamped to [_min, _max]; if the pool is short of the
// clamped amount, the remainder is paid from the caster's Hitpoints (leaving at least 1). Returns
// the amount of blood "consumed" (used to scale damage), which is the clamped intended amount.
::Remilia.payBloodCost <- function( _user, _min, _max )
{
	local pool = ::Remilia.getPool();

	local intended = pool;
	if (intended < _min) intended = _min;
	if (intended > _max) intended = _max;

	local shortfall = ::Remilia.spendPool(intended);

	if (shortfall > 0 && _user != null)
	{
		try { _user.setHitpoints(::Math.max(1, _user.getHitpoints() - shortfall)); }
		catch (e) {}
	}

	return intended;
};

// Damage = BaseDamage + consumed*BloodDamageRatio + rank bonus.
::Remilia.computeArtDamage <- function( _user, _baseDamage, _consumed )
{
	return _baseDamage + (_consumed * ::Remilia.Config.BloodDamageRatio) + ::Remilia.getArtRankBonus(_user);
};

::Remilia.computeArtDamageForKey <- function( _user, _baseDamage, _consumed, _artKey )
{
	if (_artKey == "Gungnir")
	{
		return ::Remilia.Config.GungnirDamage;
	}

	local phase = ::Remilia.getArtPhaseForKey(_artKey);
	local amount = ::Remilia.computeArtDamage(_user, _baseDamage, _consumed);
	amount = amount + ::Remilia.getGraceInitiativeDamageBonus(_user);
	amount = amount * ::Remilia.getArtTotalDamageMult(_user, phase, _artKey);
	return amount;
};

::Remilia.getArtTotalDamageMult <- function( _user, _phase, _artKey )
{
	local mult = ::Remilia.getSkillPhaseMult(_user, _phase);
	mult = mult * ::Remilia.getArtLevelMult(_user, _phase);
	mult = mult * ::Remilia.getArtStatDamageMult(_user, _artKey);
	mult = mult * ::Remilia.getArtPhaseDamageMult(_user, _phase);
	return mult;
};

::Remilia.getArtBleedDamageMult <- function( _user, _phase, _artKey )
{
	local mult = ::Remilia.getArtTotalDamageMult(_user, _phase, _artKey);
	return 1.0 + (mult - 1.0) * ::Remilia.Config.ArtBleedScalingBonusMult;
};

::Remilia.computeArtEffectValue <- function( _user, _baseValue, _artKey )
{
	if (_baseValue <= 0) return 0;

	local phase = ::Remilia.getArtPhaseForKey(_artKey);
	local amount = _baseValue;
	amount = amount * ::Remilia.getArtBleedDamageMult(_user, phase, _artKey);
	amount = ::Math.floor(amount);
	return amount < 1 ? 1 : amount;
};

::Remilia.getActorCombatStats <- function( _actor )
{
	if (_actor == null)
	{
		return null;
	}

	try { return _actor.getCombatStats(); }
	catch (e) {}

	return null;
};

::Remilia.captureCombatDamageStats <- function( _actor )
{
	local stats = ::Remilia.getActorCombatStats(_actor);
	if (stats == null)
	{
		return null;
	}

	return {
		DamageDealtHitpoints = stats.DamageDealtHitpoints,
		DamageDealtArmor = stats.DamageDealtArmor,
		DamageReceivedHitpoints = stats.DamageReceivedHitpoints,
		DamageReceivedArmor = stats.DamageReceivedArmor
	};
};

::Remilia.captureActorDamageState <- function( _actor )
{
	if (_actor == null)
	{
		return null;
	}

	local hp = 0;
	local armor = 0;
	try { hp = _actor.getHitpoints(); } catch (e) {}
	try { armor += _actor.getArmor(::Const.BodyPart.Head); } catch (e) {}
	try { armor += _actor.getArmor(::Const.BodyPart.Body); } catch (e) {}

	return {
		Hitpoints = hp,
		Armor = armor
	};
};

::Remilia.getSnapshotValue <- function( _snapshot, _field )
{
	if (_snapshot == null)
	{
		return 0;
	}

	try { return _snapshot[_field]; }
	catch (e) {}

	return 0;
};

::Remilia.getInflictedDamage <- function( _target, _hitInfo, _beforeTargetDamageState )
{
	local hp = 0;
	local armor = 0;
	try { hp = _hitInfo.DamageInflictedHitpoints; } catch (e) { hp = 0; }
	try { armor = _hitInfo.DamageInflictedArmor; } catch (e) { armor = 0; }

	if ((hp <= 0 && armor <= 0) && _beforeTargetDamageState != null && _target != null)
	{
		local after = ::Remilia.captureActorDamageState(_target);
		if (after != null)
		{
			hp = ::Math.max(0, ::Remilia.getSnapshotValue(_beforeTargetDamageState, "Hitpoints") - after.Hitpoints);
			armor = ::Math.max(0, ::Remilia.getSnapshotValue(_beforeTargetDamageState, "Armor") - after.Armor);
		}
	}

	return {
		Hitpoints = ::Math.max(0, ::Math.floor(hp)),
		Armor = ::Math.max(0, ::Math.floor(armor))
	};
};

::Remilia.addCombatDamageStats <- function( _actor, _hp, _armor, _isDealt )
{
	if (_actor == null)
	{
		return;
	}

	local hp = ::Math.max(0, ::Math.floor(_hp));
	local armor = ::Math.max(0, ::Math.floor(_armor));
	if (hp <= 0 && armor <= 0)
	{
		return;
	}

	try
	{
		local stats = ::Remilia.getActorCombatStats(_actor);
		if (stats == null)
		{
			return;
		}

		if (_isDealt)
		{
			stats.DamageDealtHitpoints = stats.DamageDealtHitpoints + hp;
			stats.DamageDealtArmor = stats.DamageDealtArmor + armor;
		}
		else
		{
			stats.DamageReceivedHitpoints = stats.DamageReceivedHitpoints + hp;
			stats.DamageReceivedArmor = stats.DamageReceivedArmor + armor;
		}
	}
	catch (e)
	{
	}
};

::Remilia.recordCombatDamage <- function( _attacker, _target, _hitInfo, _beforeAttackerStats = null, _beforeTargetStats = null, _beforeTargetDamageState = null )
{
	if (_hitInfo == null)
	{
		return;
	}

	local inflicted = ::Remilia.getInflictedDamage(_target, _hitInfo, _beforeTargetDamageState);
	local hp = inflicted.Hitpoints;
	local armor = inflicted.Armor;

	if (_attacker != null && _target != null)
	{
		local sameActor = false;
		try { sameActor = _attacker.getID() == _target.getID(); } catch (e) { sameActor = false; }
		if (!sameActor)
		{
			local missingHP = hp;
			local missingArmor = armor;
			if (_beforeAttackerStats != null)
			{
				local afterAttackerStats = ::Remilia.captureCombatDamageStats(_attacker);
				if (afterAttackerStats != null)
				{
					missingHP = ::Math.max(0, hp - (afterAttackerStats.DamageDealtHitpoints - ::Remilia.getSnapshotValue(_beforeAttackerStats, "DamageDealtHitpoints")));
					missingArmor = ::Math.max(0, armor - (afterAttackerStats.DamageDealtArmor - ::Remilia.getSnapshotValue(_beforeAttackerStats, "DamageDealtArmor")));
				}
			}
			::Remilia.addCombatDamageStats(_attacker, missingHP, missingArmor, true);
		}
	}

	local missingReceivedHP = hp;
	local missingReceivedArmor = armor;
	if (_beforeTargetStats != null)
	{
		local afterTargetStats = ::Remilia.captureCombatDamageStats(_target);
		if (afterTargetStats != null)
		{
			missingReceivedHP = ::Math.max(0, hp - (afterTargetStats.DamageReceivedHitpoints - ::Remilia.getSnapshotValue(_beforeTargetStats, "DamageReceivedHitpoints")));
			missingReceivedArmor = ::Math.max(0, armor - (afterTargetStats.DamageReceivedArmor - ::Remilia.getSnapshotValue(_beforeTargetStats, "DamageReceivedArmor")));
		}
	}
	::Remilia.addCombatDamageStats(_target, missingReceivedHP, missingReceivedArmor, false);
};

::Remilia.shouldIgnoreArmor <- function( _user, _target, _skill )
{
	try
	{
		if (_skill != null && ("ArtKey" in _skill.m) && _skill.m.ArtKey == "Gungnir")
		{
			return true;
		}
	}
	catch (e) {}

	try
	{
		if (_user != null && _target != null && ::Remilia.isRemiliaActor(_user) && _target.getSkills().hasSkill("effects.remilia_blood_mark"))
		{
			return true;
		}
	}
	catch (e) {}

	// 【2026-07-28 新增】蕾米莉亚本来就没有破甲/穿甲的概念——她的血术打的是「血」。
	// 目标一旦在流血，伤口已经开着，护甲挡不住：本次攻击完全无视护甲，直接打生命值。
	// 这条同时让「先上流血再打」成为她的正常出手顺序，与血印是两条并行的破防路径。
	try
	{
		if (_user != null && _target != null && ::Remilia.isRemiliaActor(_user)
			&& _target.getSkills().hasSkill("effects.remilia_bleed"))
		{
			return true;
		}
	}
	catch (e) {}

	return false;
};

::Remilia.getArtDamageDirect <- function( _user, _target, _skill )
{
	return ::Remilia.shouldIgnoreArmor(_user, _target, _skill) ? 1.0 : ::Remilia.Config.ArtDefaultDirectDamage;
};

::Remilia.getArtDamageArmor <- function( _user, _target, _skill, _damage )
{
	if (::Remilia.shouldIgnoreArmor(_user, _target, _skill))
	{
		return 0.0;
	}

	return ::Math.floor(_damage * ::Remilia.Config.ArtArmorDamageMult);
};

// 不造成伤害、只挂效果的血术（红魔法/绯色命运）走这里做命中判定并写日志。
// 返回 true 表示命中——调用方必须检查返回值，未命中就不要挂效果。
//
// 【历史】这个函数原本只是打一行「使用 XX 命中 YY」的纯日志函数，不做任何判定。
// 2026-07-28 改成真正的命中判定。十二个 remilia_*_skill.nut 是同一份实现的副本，
// 但只有与自己 ArtKey 匹配的那个分支会真正执行，所以只需改 remilia_blood_mark_skill.nut。
::Remilia.logArtHit <- function( _user, _target, _skill )
{
	if (_user == null || _target == null || _skill == null) return false;

	return ::Remilia.rollAttack(_user, _target, _skill,
		::Remilia.isArtRanged(_skill), ::Remilia.artAlwaysHits(_skill));
};

// 这个血术是否不做命中判定。目前只有神枪「冈格尼尔」。
::Remilia.artAlwaysHits <- function( _skill )
{
	try
	{
		if (_skill != null && ("ArtKey" in _skill.m) && _skill.m.ArtKey == "Gungnir") return true;
	}
	catch (e) {}

	return false;
};

// 这个血术按远程还是近战算命中率。与 getArtScalingStat 的分类保持一致。
::Remilia.isArtRanged <- function( _skill )
{
	try
	{
		if (_skill == null || !("ArtKey" in _skill.m)) return false;
		local k = _skill.m.ArtKey;
		return k == "BloodMark" || k == "BloodRiver" || k == "ForeverScarlet"
			|| k == "Impaled" || k == "Ecstasy" || k == "Gungnir";
	}
	catch (e) {}

	return false;
};

// 对目标结算一次血术伤害并施加流血，伤害来源记为 _user。
// _skill 是血术实例（吸血 hook 要靠它识别）。
//
// 【2026-07-28】这里现在会**先做命中判定**（神枪除外）。之前是必定命中，
// 战斗记录里也只有一行「使用 XX 命中 YY」，没有几率和掷骰。
// 未命中时直接返回，不结算伤害、不施加流血。
::Remilia.dealArtDamage <- function( _user, _target, _damage, _skill )
{
	if (_target == null)
	{
		return;
	}

	// ---- 命中判定 ----
	local alwaysHits = ::Remilia.artAlwaysHits(_skill);
	if (!::Remilia.rollAttack(_user, _target, _skill, ::Remilia.isArtRanged(_skill), alwaysHits))
	{
		return;
	}

	try
	{
		local beforeAttackerStats = ::Remilia.captureCombatDamageStats(_user);
		local beforeTargetStats = ::Remilia.captureCombatDamageStats(_target);
		local beforeTargetDamageState = ::Remilia.captureActorDamageState(_target);
		local hitInfo = clone ::Const.Tactical.HitInfo;
		local damage = ::Math.floor(_damage);
		local ignoresArmor = ::Remilia.shouldIgnoreArmor(_user, _target, _skill);
		// 打头判定：与原版同一套概率与倍率（防御方 HitChance / DamageAgainstMult）。
		// 之前写死 Body，等于永远不爆头、也永远不损坏头盔。
		local part = ::Remilia.rollBodyPart(_target);
		if (part.BodyPart == ::Const.BodyPart.Head) ::Remilia.logHeadHit(_user, _target);

		hitInfo.DamageRegular = damage;
		hitInfo.DamageArmor = ::Remilia.getArtDamageArmor(_user, _target, _skill, damage);
		hitInfo.DamageDirect = ::Remilia.getArtDamageDirect(_user, _target, _skill);
		hitInfo.BodyPart = part.BodyPart;
		hitInfo.BodyDamageMult = part.DamageMult;
		hitInfo.FatalityChanceMult = 0.0;
		try { _skill.getContainer().onBeforeTargetHit(_skill, _target, hitInfo); } catch (e) {}
		_target.onDamageReceived(_user, _skill, hitInfo);
		::Remilia.recordCombatDamage(_user, _target, hitInfo, beforeAttackerStats, beforeTargetStats, beforeTargetDamageState);

		// 伤害明细：原版由引擎自己打，自定义 HitInfo 这条路要手动补
		try
		{
			local inflicted = ::Remilia.getInflictedDamage(_target, hitInfo, beforeTargetDamageState);
			::Remilia.logDamageDetail(_user, _target, inflicted.Hitpoints, inflicted.Armor, ignoresArmor);
		}
		catch (e) {}

		if (_user != null && _user.isAlive() && !_user.isDying())
		{
			try { _skill.getContainer().onTargetHit(_skill, _target, hitInfo.BodyPart, hitInfo.DamageInflictedHitpoints, hitInfo.DamageInflictedArmor); } catch (e) {}
		}

		local targetCanBleed = false;
		try
		{
			targetCanBleed = _target.isAlive() && !_target.isDying() && _target.isPlacedOnMap();
		}
		catch (e)
		{
			targetCanBleed = false;
		}

		if (targetCanBleed)
		{
			::Remilia.applyBleed(_target, _user);
		}
	}
	catch (e)
	{
		::Remilia.log("dealArtDamage error: " + e);
	}
};

// A teleport landing tile for Remilia leap_aoe skills. Unlike the old hunting-style leap, these
// skills target an empty tile directly, then damage enemies around the landing point.
::Remilia.getLeapLandingTile <- function( _user, _targetTile )
{
	if (_user == null || _targetTile == null)
	{
		return null;
	}

	try
	{
		if (_targetTile.IsEmpty)
		{
			local userTile = _user.getTile();
			if (::Math.abs(_targetTile.Level - userTile.Level) <= 1)
			{
				return _targetTile;
			}
			return null;
		}
	}
	catch (e) {}

	return ::Remilia.findLandingTileNear(_user, _targetTile);
};

::Remilia.playDarkflightSound <- function( _skill, _sounds, _pos )
{
	try
	{
		if (_skill != null && _sounds != null && _sounds.len() > 0)
		{
			::Sound.play(_sounds[::Math.rand(0, _sounds.len() - 1)], ::Const.Sound.Volume.Skill, _pos);
		}
	}
	catch (e) {}
};

::Remilia.getDarkflightParticleScale <- function( _skill )
{
	try
	{
		if (_skill != null && ("m" in _skill) && ("ArtKey" in _skill.m) && _skill.m.ArtKey == "RedMoonArrival")
		{
			return ::Remilia.Config.RedMoonArrivalParticleScale;
		}
	}
	catch (e) {}

	return 1.0;
};

::Remilia.getDarkflightParticleBrightness <- function( _skill )
{
	try
	{
		if (_skill != null && ("m" in _skill) && ("ArtKey" in _skill.m) && _skill.m.ArtKey == "RedMoonArrival")
		{
			return ::Remilia.Config.RedMoonArrivalParticleBrightness;
		}
	}
	catch (e) {}

	return 1.0;
};

::Remilia.cloneDarkflightStage <- function( _stage, _scaleMult )
{
	local out = {};

	try
	{
		foreach( k, v in _stage )
		{
			out[k] <- v;
		}

		if (_scaleMult != 1.0)
		{
			if ("ScaleMin" in out) out.ScaleMin = out.ScaleMin * _scaleMult;
			if ("ScaleMax" in out) out.ScaleMax = out.ScaleMax * _scaleMult;
		}
	}
	catch (e) {}

	return out;
};

::Remilia.cloneDarkflightStages <- function( _stages, _scaleMult )
{
	if (_scaleMult == 1.0) return _stages;

	local out = [];
	try
	{
		foreach( stage in _stages )
		{
			out.push(::Remilia.cloneDarkflightStage(stage, _scaleMult));
		}
	}
	catch (e) { return _stages; }

	return out;
};

::Remilia.scaleDarkflightParticleCount <- function( _value, _mult )
{
	if (_mult == 1.0) return _value;
	return ::Math.max(1, ::Math.floor(_value * _mult + 0.5));
};

::Remilia.spawnDarkflightParticles <- function( _skill, _particles, _tile )
{
	try
	{
		if (_skill == null || _particles == null || _tile == null || _particles.len() == 0)
		{
			return;
		}

		local scaleMult = ::Remilia.getDarkflightParticleScale(_skill);
		local brightnessMult = ::Remilia.getDarkflightParticleBrightness(_skill);

		for( local i = 0; i < _particles.len(); i = ++i )
		{
			local p = _particles[i];
			local quantity = ::Remilia.scaleDarkflightParticleCount(p.Quantity, brightnessMult);
			local lifetimeQuantity = ::Remilia.scaleDarkflightParticleCount(p.LifeTimeQuantity, brightnessMult);
			local spawnRate = ::Remilia.scaleDarkflightParticleCount(p.SpawnRate, brightnessMult);
			local stages = ::Remilia.cloneDarkflightStages(p.Stages, scaleMult);
			::Tactical.spawnParticleEffect(false, p.Brushes, _tile, p.Delay, quantity, lifetimeQuantity, spawnRate, stages);
		}
	}
	catch (e)
	{
		::Remilia.log("darkflight particles error: " + e);
	}
};

::Remilia.restoreDarkflightColors <- function( _tag )
{
	try { _tag.User.restoreSpriteColors(); } catch (e) {}
};

::Remilia.teleportWithDarkflight <- function( _skill, _user, _landing )
{
	if (_skill == null || _user == null || _landing == null)
	{
		return false;
	}

	try
	{
		local origin = _user.getTile();
		local startVisible = origin != null && origin.IsVisibleForPlayer;
		local endVisible = _landing.IsVisibleForPlayer;
		local ignoreColors = !startVisible && !endVisible;
		local startSounds = [
			"sounds/enemies/vampire_takeoff_01.wav",
			"sounds/enemies/vampire_takeoff_02.wav",
			"sounds/enemies/vampire_takeoff_03.wav"
		];
		local endSounds = [
			"sounds/enemies/vampire_landing_01.wav",
			"sounds/enemies/vampire_landing_02.wav",
			"sounds/enemies/vampire_landing_03.wav"
		];

		if (startVisible)
		{
			if ("DarkflightStartParticles" in ::Const.Tactical)
			{
				::Remilia.spawnDarkflightParticles(_skill, ::Const.Tactical.DarkflightStartParticles, origin);
			}

			::Remilia.playDarkflightSound(_skill, startSounds, _user.getPos());
		}

		if (!ignoreColors)
		{
			_user.storeSpriteColors();
			_user.fadeTo(::createColor("00000000"), startVisible ? 250 : 0);
		}

		::Tactical.getNavigator().teleport(_user, _landing, null, null, false);

		if (endVisible)
		{
			if ("DarkflightEndParticles" in ::Const.Tactical)
			{
				::Remilia.spawnDarkflightParticles(_skill, ::Const.Tactical.DarkflightEndParticles, _landing);
			}

			::Remilia.playDarkflightSound(_skill, endSounds, _user.getPos());
		}

		if (!ignoreColors)
		{
			_user.fadeToStoredColors(350);
			::Time.scheduleEvent(::TimeUnit.Virtual, 350, ::Remilia.restoreDarkflightColors, { User = _user });
		}

		return true;
	}
	catch (e)
	{
		::Remilia.log("darkflight teleport error: " + e);
		try { ::Tactical.getNavigator().teleport(_user, _landing, null, null, false); }
		catch (fallbackErr) { ::Remilia.log("fallback teleport error: " + fallbackErr); }
	}

	return false;
};

// All tiles within _radius of _center (excluding the centre), via hex adjacency. Used to
// highlight an Art's area of effect while the player is aiming.
::Remilia.getTilesAround <- function( _center, _radius )
{
	local result = [];

	if (_center == null)
	{
		return result;
	}

	local seen = {};
	seen[_center.SquareCoords.X + "_" + _center.SquareCoords.Y] <- true;
	local frontier = [_center];

	for( local step = 0; step < _radius; step = ++step )
	{
		local nextFrontier = [];

		foreach( t in frontier )
		{
			for( local d = 0; d < 6; d = ++d )
			{
				if (!t.hasNextTile(d))
				{
					continue;
				}

				local n = t.getNextTile(d);
				if (n == null)
				{
					continue;
				}

				local key = n.SquareCoords.X + "_" + n.SquareCoords.Y;
				if (key in seen)
				{
					continue;
				}

				seen[key] <- true;
				result.push(n);
				nextFrontier.push(n);
			}
		}

		frontier = nextFrontier;
	}

	return result;
};

// All living, non-allied actors within _radius tiles of the caster.
::Remilia.getEnemiesAround <- function( _user, _radius )
{
	local ret = [];

	if (_user == null || !_user.isPlacedOnMap())
	{
		return ret;
	}

	local userTile = _user.getTile();

	foreach( instances in ::Tactical.Entities.getAllInstances() )
	{
		foreach( actor in instances )
		{
			if (actor == null || !actor.isAlive() || !actor.isPlacedOnMap())
			{
				continue;
			}

			if (actor.getID() == _user.getID() || actor.isAlliedWith(_user))
			{
				continue;
			}

			if (userTile.getDistanceTo(actor.getTile()) <= _radius)
			{
				ret.push(actor);
			}
		}
	}

	return ret;
};

// Hex direction (0-5) from _from to an adjacent _to, or -1 if not adjacent.
::Remilia.getDirection <- function( _from, _to )
{
	if (_from == null || _to == null)
	{
		return -1;
	}

	for( local d = 0; d < 6; d = ++d )
	{
		if (!_from.hasNextTile(d))
		{
			continue;
		}

		local n = _from.getNextTile(d);
		if (n != null && n.SquareCoords.X == _to.SquareCoords.X && n.SquareCoords.Y == _to.SquareCoords.Y)
		{
			return d;
		}
	}

	return -1;
};

// A straight line of _length tiles starting at _targetTile, continuing away from the caster
// (target + tiles "behind" it). Used by Impaled / Ecstasy.
::Remilia.getLineTiles <- function( _user, _targetTile, _length )
{
	local tiles = [];
	if (_targetTile == null)
	{
		return tiles;
	}

	local d = ::Remilia.getDirection(_user.getTile(), _targetTile);
	tiles.push(_targetTile);
	if (d == -1)
	{
		return tiles;
	}

	local cur = _targetTile;
	for( local i = 1; i < _length; i = ++i )
	{
		if (!cur.hasNextTile(d))
		{
			break;
		}
		cur = cur.getNextTile(d);
		if (cur == null)
		{
			break;
		}
		tiles.push(cur);
	}

	return tiles;
};

// The three caster-adjacent tiles in the arc facing _targetTile (the tile toward the target,
// plus the two flanking it). Used by Slash.
::Remilia.getConeTiles <- function( _user, _targetTile )
{
	local tiles = [];
	local ut = _user.getTile();
	local d = ::Remilia.getDirection(ut, _targetTile);
	if (d == -1)
	{
		if (_targetTile != null) tiles.push(_targetTile);
		return tiles;
	}

	foreach( dd in [d, (d + 5) % 6, (d + 1) % 6] )
	{
		if (ut.hasNextTile(dd))
		{
			local n = ut.getNextTile(dd);
			if (n != null) tiles.push(n);
		}
	}

	return tiles;
};

// The Slash arc plus the tile directly behind each of the three front tiles. Used by Sanguine.
::Remilia.getConeBehindTiles <- function( _user, _targetTile )
{
	local tiles = [];
	local ut = _user.getTile();
	local d = ::Remilia.getDirection(ut, _targetTile);
	if (d == -1)
	{
		if (_targetTile != null) tiles.push(_targetTile);
		return tiles;
	}

	foreach( dd in [d, (d + 5) % 6, (d + 1) % 6] )
	{
		if (!ut.hasNextTile(dd))
		{
			continue;
		}
		local front = ut.getNextTile(dd);
		if (front == null)
		{
			continue;
		}
		tiles.push(front);

		if (front.hasNextTile(dd))
		{
			local behind = front.getNextTile(dd);
			if (behind != null) tiles.push(behind);
		}
	}

	return tiles;
};

// An empty tile adjacent to _targetTile that the caster can leap onto - the one nearest the
// caster (so the leap lands on the near side). Returns null if the target is fully surrounded.
::Remilia.findLandingTileNear <- function( _user, _targetTile )
{
	if (_user == null || _targetTile == null)
	{
		return null;
	}

	local userTile = _user.getTile();
	local best = null;
	local bestDist = 9999;

	for( local d = 0; d < 6; d = ++d )
	{
		if (!_targetTile.hasNextTile(d))
		{
			continue;
		}

		local t = _targetTile.getNextTile(d);
		if (t == null || !t.IsEmpty)
		{
			continue;
		}

		if (::Math.abs(t.Level - userTile.Level) > 1)
		{
			continue;
		}

		local dist = userTile.getDistanceTo(t);
		if (dist < bestDist)
		{
			bestDist = dist;
			best = t;
		}
	}

	return best;
};

// The living, non-allied actors standing on any of _tiles.
::Remilia.getActorsOnTiles <- function( _tiles, _user )
{
	local ret = [];

	foreach( tile in _tiles )
	{
		if (tile == null || !tile.IsOccupiedByActor)
		{
			continue;
		}

		local a = tile.getEntity();
		if (a == null || !a.isAlive())
		{
			continue;
		}

		if (_user != null && (a.getID() == _user.getID() || a.isAlliedWith(_user)))
		{
			continue;
		}

		ret.push(a);
	}

	return ret;
};

