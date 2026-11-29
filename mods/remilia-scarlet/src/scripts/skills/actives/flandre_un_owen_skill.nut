// U.N.Owen就是她吗？：远程单体，必中必致残，每场战斗限 2 次。
// 单级继承 scripts/skills/skill —— 不要再套一层基类，两级继承会让 this.skill 取不到，
// getTooltip/isUsable 一调用就抛异常，表现是「技能图标在但没有面板」。
this.flandre_un_owen_skill <- this.inherit("scripts/skills/skill", {
	m = {
		SkillKey = "UNOwen"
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

	function onVerifyTarget( _originTile, _targetTile )
	{
		if (!this.skill.onVerifyTarget(_originTile, _targetTile)) return false;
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
		if (!::Flandre.skillUsable(_user, this.m.SkillKey)) return false;

		local ok = false;
		try { ok = this.cast(_user, _targetTile); }
		catch (e) { ::Flandre.log("onUse(UNOwen) error: " + e); return false; }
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
		local target = null;
		try { target = _targetTile.getEntity(); } catch (e) { return false; }
		if (target == null) return false;
		try { if (!target.isAlive() || target.isDying()) return false; } catch (e) { return false; }

		local spec = ::Flandre.skillSpec("UNOwen");

		try
		{
			this.spawnIcon("status_effect_01", _targetTile);
			::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(_user) + "Got it" + ::Const.UI.getColorizedEntityName(target) + "The \"eye\".");
		}
		catch (e) {}

		// 必定致残：阈值压到极低。不能传 0，引擎把 0 当作「禁用致残」直接跳过。
		// 这也是芙兰唯一必定命中、唯一不掷伤害区间的技能（spec.AlwaysHits = true，且没有 DamageMin/Max），
		// 所以这里仍然直接用 spec.Damage 的定值，只套等级/属性成长。
		::Flandre.strike(_user, target, ::Flandre.scaleDamage(_user, spec.Damage, this.m.SkillKey), this,
			::Flandre.Config.InjuryThresholdMultGuaranteed, spec.Bleed, this.m.SkillKey);
		return true;
	}
});
