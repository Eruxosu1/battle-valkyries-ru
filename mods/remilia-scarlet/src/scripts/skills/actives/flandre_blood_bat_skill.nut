// 吸血鬼突袭：位移 + 落点范围伤害。形态与数值与大小姐一致。
// 单级继承 scripts/skills/skill —— 不要再套一层基类，两级继承会让 this.skill 取不到，
// getTooltip/isUsable 一调用就抛异常，表现是「技能图标在但没有面板」。
this.flandre_blood_bat_skill <- this.inherit("scripts/skills/skill", {
	m = {
		SkillKey = "BloodBat"
	},

	function create()
	{
		// 【不要调用 this.skill.create()】create() 执行时继承链还没建好，
		// this.skill 上还没有 create，会抛 "the index 'create' does not exist"，
		// 结果七个技能全部实例化失败、技能组整个消失。大小姐的技能文件同样不调父类 create。
		// 字段由 setupSkill 直接赋值即可。2026-07-27 实测踩过。
		::Flandre.setupSkill(this, this.m.SkillKey, this.Const);
	}

	function isUsable()
	{
		if (!this.skill.isUsable()) return false;
		local user = null;
		try { user = this.getContainer().getActor(); } catch (e) { return false; }
		return ::Flandre.skillUsable(user, this.m.SkillKey);
	}

	function getTooltip()
	{
		local ret = this.skill.getTooltip();
		local user = null;
		try { user = this.getContainer().getActor(); } catch (e) {}
		return ::Flandre.appendSkillTooltip(ret, this.m.SkillKey, user, this.Const);
	}

	// 【2026-07-28 修复「完全无法选择位置移动」】
	// 真正的原因在 setupSkill：原版 m.IsTargetingActor 默认是 true（只能点在有单位的格子上），
	// 而这个技能要点空地。以前没把它置 false，所以空地永远点不中。
	// 这里同时补上原版的基础检查（射程/视野），之前直接 return 也绕过了那些。
	function onVerifyTarget( _originTile, _targetTile )
	{
		// 【不要把这个局部变量叫 base】base 是 Squirrel 的保留字（用于访问基类）。
		// 2026-07-28：这里原本写的是 `local base = false;`，整个文件编译失败，
		// 日志里是 Failed to load script file ... Reason: "expected 'IDENTIFIER'" line:47。
		// 后果是 ::new() 返回空壳、skill_container.add() 调 isStacking() 抛异常、
		// 技能从头到尾没被授予 —— 表现和「技能坏了」一模一样，而且埋点日志一条都不会出现。
		local baseOk = false;
		try { baseOk = this.skill.onVerifyTarget(_originTile, _targetTile); }
		catch (e) { return false; }

		if (!baseOk)
		{
			return false;
		}

		local user = null;
		try { user = this.getContainer().getActor(); } catch (e) {}
		return ::Flandre.verifyTarget(this.m.SkillKey, user, _originTile, _targetTile);
	}

	function onTargetSelected( _targetTile )
	{
		local user = null;
		try { user = this.getContainer().getActor(); } catch (e) { return; }
		::Flandre.highlightTargets(this, this.m.SkillKey, user, _targetTile);
	}

	function onUse( _user, _targetTile )
	{
		if (_user == null) return false;
		try { if (!_user.isAlive()) return false; } catch (e) { return false; }

		if (!::Flandre.skillUsable(_user, this.m.SkillKey))
		{
			return false;
		}

		local ok = false;
		try { ok = this.cast(_user, _targetTile); }
		catch (e) { ::Flandre.log("flandre_blood_bat onUse error: " + e); return false; }
		if (!ok) return false;

		local self = this;
		local tile = _targetTile;
		::Flandre.afterSkillUse(_user, this.m.SkillKey, this.m.IsAttack, function () {
			self.cast(_user, tile);
		});

		return true;
	}

	function cast( _user, _targetTile )
	{
		if (_targetTile == null) return false;
		local spec = ::Flandre.skillSpec("BloodBat");

		// 【2026-07-28 修复：无法传送】
		// 两个坑叠在一起：
		//   1. 原来是手动 removeEntity / addEntity / setPos 三件套。BB 的实体位置不止这三样——
		//      导航器还要更新占位、视野、AI 寻路图，手搓会得到「技能放了但人没动」。
		//   2. 原来还先判 `if (_targetTile.IsOccupied) return false;` 就直接放弃。大小姐从不这么做，
		//      她把「点到的格子不能站」交给 getLeapLandingTile 去找一个附近的落点。
		// 现在整条路径复用她那条已经调稳的实现（顺带白送起落的黑雾粒子和音效）。
		try
		{
			local landing = ::Remilia.getLeapLandingTile(_user, _targetTile);
			if (landing == null)
			{
				return false;
			}

			::Remilia.teleportWithDarkflight(this, _user, landing);
		}
		catch (e) { ::Flandre.log("flandre_blood_bat teleport error: " + e); return false; }

		try
		{
			this.spawnIcon("status_effect_01", _user.getTile());
			::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(_user) + "They turned into a swarm of bats and arrived suddenly.");
		}
		catch (e) {}

		foreach( v in ::Flandre.collectTargets(_user, spec.Radius, false) )
		{
			// collectTargets already excludes the caster, but retain this final guard for
			// entity wrappers that compare unequal while referring to the same actor.
			if (::Flandre.isSameActor(_user, v))
			{
				continue;
			}
			::Flandre.strike(_user, v, ::Flandre.rollDamage(_user, this.m.SkillKey), this, null, spec.Bleed, this.m.SkillKey);
		}
		return true;
	}
});
