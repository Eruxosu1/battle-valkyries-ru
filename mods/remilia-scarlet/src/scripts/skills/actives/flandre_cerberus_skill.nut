// 地狱犬之剪：近战随机单体，贯穿直线 2 格，会误伤友军。折反射的反击也调 castCerberus()。
// 单级继承 scripts/skills/skill —— 不要再套一层基类，两级继承会让 this.skill 取不到，
// getTooltip/isUsable 一调用就抛异常，表现是「技能图标在但没有面板」。
this.flandre_cerberus_skill <- this.inherit("scripts/skills/skill", {
	m = {
		SkillKey = "Cerberus"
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

	// 随机系技能同样要先让玩家点一格：显示可选范围、点击才触发。
	// 点在哪一格不影响结果——实际被贯穿的目标在 cast() 里随机挑。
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

	// 供折反射的反击复用：对指定目标（及其身后一格）执行一次。
	function castCerberus( _user, _target )
	{
		if (_user == null || _target == null) return false;
		local spec = ::Flandre.skillSpec("Cerberus");

		try { if (_user.isPlacedOnMap()) this.spawnIcon("status_effect_01", _user.getTile()); } catch (e) {}

		local victims = ::Flandre.getLineTargets(_user, _target, spec.Length);
		try { ::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(_user) + "The Cerberus Scissors runs through" + victims.len() + "goal."); } catch (e) {}

		foreach( v in victims )
		{
			// 敌我通吃，命中友军时同样从其身上吸血。
			// 每个目标各掷一次伤害、各做一次命中判定（可能前面打中后面打空）。
			::Flandre.strike(_user, v, ::Flandre.rollDamage(_user, this.m.SkillKey), this, null, spec.Bleed, this.m.SkillKey);
		}
		return true;
	}

	function onUse( _user, _targetTile )
	{
		if (_user == null) return false;
		try { if (!_user.isAlive()) return false; } catch (e) { return false; }
		if (!::Flandre.skillUsable(_user, this.m.SkillKey)) return false;

		local ok = false;
		try { ok = this.cast(_user, _targetTile); }
		catch (e) { ::Flandre.log("onUse(Cerberus) error: " + e); return false; }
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
		local spec = ::Flandre.skillSpec("Cerberus");
		local target = ::Flandre.pickRandomTarget(_user, spec.Range, true);
		if (target == null) return false;
		return this.castCerberus(_user, target);
	}
});
