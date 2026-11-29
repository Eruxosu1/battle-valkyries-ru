// One-time Scarlet sister join events. For now this registers Remilia's standalone
// recruitment event for non-Remilia origins; Flandre gets her own separate event later.

::Remilia.JoinEventDoneFlag <- "remilia.join_event_done";
::Remilia.JoinEventScript <- "scripts/events/events/remilia_join_event";

::Remilia.hasRemiliaInRoster <- function()
{
	try
	{
		foreach( bro in ::World.getPlayerRoster().getAll() )
		{
			if (bro != null && ::Remilia.isRemiliaActor(bro))
			{
				return true;
			}
		}
	}
	catch (e) {}

	return false;
};

::Remilia.grantJoinRemiliaLevels <- function( _bro )
{
	if (_bro == null)
	{
		return;
	}

	try
	{
		local talents = _bro.getTalents();
		talents.resize(::Const.Attributes.COUNT, 0);

		foreach( key, stars in ::Remilia.Config.OriginTalents )
		{
			if (key in ::Const.Attributes)
			{
				talents[::Const.Attributes[key]] = stars;
			}
		}

		// 【不要调用 fillTalentValues()】它随机找 3 个「还是 0」的天赋槽填星，
		// 而上面已经把全部 8 个属性的星设满了 -> 永远找不到 0 -> 死循环，游戏卡在加载界面。
		// （resize(COUNT, 0) 只给新增槽位填 0，不清零已有值。）2026-07-27 实测踩过。
	}
	catch (e) { ::Remilia.log("join talents error: " + e); }

	try
	{
		local targetLevel = ::Math.max(1, ::Remilia.Config.OriginStartLevel);
		_bro.m.Level = targetLevel;
		_bro.m.LevelUps = targetLevel - 1;
		_bro.m.PerkPoints = ("OriginStartPerkPoints" in ::Remilia.Config)
			? ::Remilia.Config.OriginStartPerkPoints
			: targetLevel - 1 + ::Remilia.Config.OriginExtraPerkPoints;
		_bro.m.Attributes = [];
		_bro.fillAttributeLevelUpValues(::Const.XP.MaxLevelWithPerkpoints - 1);
	}
	catch (e2) { ::Remilia.log("join levels error: " + e2); }
};

::Remilia.prepareJoinRemilia <- function( _bro )
{
	if (_bro == null)
	{
		return null;
	}

	try { _bro.m.HireTime = ::Time.getVirtualTimeF(); } catch (e) {}
	try { _bro.setStartValuesEx([::Remilia.Config.OriginBackground], false); } catch (e0) { ::Remilia.log("join setStartValuesEx error: " + e0); }
	try { _bro.setGender(1, true); } catch (e1) {}
	try { _bro.setName(::Remilia.Config.OriginName); } catch (e2) {}
	try { _bro.setTitle(::Remilia.Config.OriginTitle); } catch (e3) {}
	try { _bro.setPlaceInFormation(4); } catch (e4) {}

	try { ::Remilia.makeRemilia(_bro, ::Remilia.Config.RemiliaRank); } catch (e5) { ::Remilia.log("join makeRemilia error: " + e5); }
	try { ::Remilia.grantJoinRemiliaLevels(_bro); } catch (e5b) {}

	local fixedSkills = [
		"scripts/skills/traits/remilia_night_king_trait",
		"scripts/skills/special/remilia_jigong_skill",
		"scripts/skills/special/remilia_pride_skill"
	];

	foreach( script in fixedSkills )
	{
		try
		{
			local skill = ::new(script);
			if (!_bro.getSkills().hasSkill(skill.getID()))
			{
				_bro.getSkills().add(skill);
			}
		}
		catch (skillErr) { ::Remilia.log("join fixed skill " + script + " error: " + skillErr); }
	}

	try { _bro.getFlags().set("remilia.skin", "lorelei"); } catch (e6) {}
	try { _bro.getSkills().update(); } catch (e7) {}
	try { if ("refreshSkinForActor" in ::Remilia) ::Remilia.refreshSkinForActor(_bro, true); } catch (e8) {}

	return _bro;
};

::Remilia.MH.hook("scripts/events/event_manager", function(q) {
	q.create = @(__original) function()
	{
		__original();

		try
		{
			local event = this.new(::Remilia.JoinEventScript);
			this.m.Events.push(event);
			::Remilia.log("Remilia join event registered");
		}
		catch (e)
		{
			::Remilia.log("join event register error: " + e);
		}
	}
});
