// 四重存在：远程随机单体连击。指定范围内每段重新随机一个单位，友军也可能被选中。
// 单级继承 scripts/skills/skill —— 不要再套一层基类，两级继承会让 this.skill 取不到，
// getTooltip/isUsable 一调用就抛异常，表现是「技能图标在但没有面板」。
this.flandre_four_of_a_kind_skill <- this.inherit("scripts/skills/skill", {
	m = {
		SkillKey = "FourOfAKind"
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
		catch (e) { ::Flandre.log("onUse(FourOfAKind) error: " + e); return false; }
		if (!ok) return false;

		local self = this;
		local tile = _targetTile;
		::Flandre.afterSkillUse(_user, this.m.SkillKey, this.m.IsAttack, function () {
			self.cast(_user, tile);
		});

		return true;
	}

	function collectVictims( _user, _targetTile, _radius )
	{
		local victims = [];
		if (_user == null || _targetTile == null) return victims;

		try
		{
			foreach( instances in ::Tactical.Entities.getAllInstances() )
			{
				foreach( e in instances )
				{
					try
					{
						if (e == null || ::Flandre.isSameActor(e, _user)) continue;
						if (!e.isAlive() || e.isDying() || !e.isPlacedOnMap()) continue;
						if (_targetTile.getDistanceTo(e.getTile()) > _radius) continue;
						victims.push(e);
					}
					catch (e2) {}
				}
			}
		}
		catch (e) { ::Flandre.log("four of a kind collect error: " + e); }

		return victims;
	}

	function cast( _user, _targetTile )
	{
		if (_targetTile == null) return false;
		local spec = ::Flandre.skillSpec("FourOfAKind");

		try
		{
			this.spawnIcon("status_effect_01", _targetTile);
			::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(_user) + "Let four selves appear at the same time.");
		}
		catch (e) {}

		local victims = this.collectVictims(_user, _targetTile, spec.Radius);

		if (victims.len() == 0) return false;

		for( local i = 0; i < spec.Hits; i = ++i )
		{
			local candidates = [];
			foreach( v in victims )
			{
				try
				{
					if (!v.isAlive() || v.isDying()) continue;
					if (!v.isPlacedOnMap()) continue;
					if (_targetTile.getDistanceTo(v.getTile()) > spec.Radius) continue;
					candidates.push(v);
				}
				catch (e) {}
			}

			if (candidates.len() == 0) break;

			local target = null;
			try { target = candidates[::Math.rand(0, candidates.len() - 1)]; }
			catch (ePick) { target = candidates[0]; }
			if (target == null) continue;

			// 四段各自随机目标、各自掷伤害、各自判定命中。
			try { ::Flandre.strike(_user, target, ::Flandre.rollDamage(_user, this.m.SkillKey), this, null, spec.Bleed, this.m.SkillKey); }
			catch (eStrike) {}
		}
		return true;
	}
});
