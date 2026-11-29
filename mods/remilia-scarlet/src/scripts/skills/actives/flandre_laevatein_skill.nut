// 莱瓦汀：近战 AOE，自身周围 2 格的全部单位（含友军）。
// 单级继承 scripts/skills/skill —— 不要再套一层基类，两级继承会让 this.skill 取不到，
// getTooltip/isUsable 一调用就抛异常，表现是「技能图标在但没有面板」。
this.flandre_laevatein_skill <- this.inherit("scripts/skills/skill", {
	m = {
		SkillKey = "Laevatein"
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

	// 以自身为中心的 AOE：可选范围就是半径本身，点范围内任意一格即可施放。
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
		catch (e) { ::Flandre.log("onUse(Laevatein) error: " + e); return false; }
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
		local spec = ::Flandre.skillSpec("Laevatein");
		local victims = ::Flandre.collectTargets(_user, spec.Radius, true);
		if (victims.len() == 0) return false;

		try
		{
			if (_user.isPlacedOnMap()) this.spawnIcon("status_effect_01", _user.getTile());
			::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(_user) + "Swing out Laevatein," + victims.len() + "A figure was caught in the fire.");
		}
		catch (e) {}

		foreach( v in victims )
		{
			// 莱瓦汀在 config 里配的是 ArmorMult 2.0 / DirectMult 0.0：完全不穿甲、护甲伤害翻倍
			::Flandre.strike(_user, v, ::Flandre.rollDamage(_user, this.m.SkillKey), this, null, spec.Bleed, this.m.SkillKey);
		}
		return true;
	}
});
