// 折反射：低消耗的反击启动技能，持续 2 回合。实际拦截在 flandre/hooks/counter.nut。
// 单级继承 scripts/skills/skill —— 不要再套一层基类，两级继承会让 this.skill 取不到，
// getTooltip/isUsable 一调用就抛异常，表现是「技能图标在但没有面板」。
this.flandre_refraction_skill <- this.inherit("scripts/skills/skill", {
	m = {
		SkillKey = "Refraction"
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

	function onUse( _user, _targetTile )
	{
		if (_user == null) return false;
		try { if (!_user.isAlive()) return false; } catch (e) { return false; }
		if (!::Flandre.skillUsable(_user, this.m.SkillKey)) return false;

		local ok = false;
		try { ok = this.cast(_user, _targetTile); }
		catch (e) { ::Flandre.log("onUse(Refraction) error: " + e); return false; }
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
		if (_user == null) return false;

		try
		{
			local id = ::Flandre.Config.RefractionEffectID;
			local skills = _user.getSkills();
			if (skills.hasSkill(id))
			{
				skills.getSkillByID(id).setTurns(::Flandre.Config.RefractionTurns);
			}
			else
			{
				local e = ::new(::Flandre.Config.RefractionEffectScript);
				e.setTurns(::Flandre.Config.RefractionTurns);
				skills.add(e);
			}
			skills.update();
		}
		catch (e) { ::Flandre.log("refraction apply error: " + e); return false; }

		try
		{
			if (_user.isPlacedOnMap()) this.spawnIcon("status_effect_01", _user.getTile());
			::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(_user) + "Opened Refraction.");
		}
		catch (e) {}
		return true;
	}
});
