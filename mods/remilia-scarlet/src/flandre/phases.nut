// 芙兰朵露的两阶段系统。
//
// 与大小姐的血潮完全无关：她靠本场战斗的击杀数推进，计数器独立，
// 战斗结束自己重置，不碰血池也不碰血潮。

::Flandre.Phase <- {
	One = 0,
	Two = 1
};

::Flandre.Battle <- {
	Phase = 0,
	Kills = 0
};

::Flandre.getPhase <- function()
{
	return ::Flandre.Battle.Phase;
};

::Flandre.getKills <- function()
{
	return ::Flandre.Battle.Kills;
};

::Flandre.getPhaseName <- function( _phase )
{
	return _phase >= ::Flandre.Phase.Two ? "second stage" : "first stage";
};

::Flandre.resetBattle <- function()
{
	::Flandre.Battle.Phase = ::Flandre.Phase.One;
	::Flandre.Battle.Kills = 0;

	try
	{
		if (::World != null && ::World.getPlayerRoster() != null)
		{
			foreach( bro in ::World.getPlayerRoster().getAll() )
			{
				::Flandre.resetActorBattleState(bro);
			}
		}
	}
	catch (e) {}

	local actor = ::Flandre.getFlandreOnField();
	::Flandre.resetActorBattleState(actor);
};

// 场上的芙兰（可能没有）
::Flandre.getFlandreOnField <- function()
{
	try
	{
		foreach( instances in ::Tactical.Entities.getAllInstances() )
		{
			foreach( actor in instances )
			{
				try
				{
					if (actor != null && ::Flandre.isFlandreActor(actor) && actor.isAlive() && actor.isPlacedOnMap())
					{
						return actor;
					}
				}
				catch (e2) {}
			}
		}
	}
	catch (e) {}

	return null;
};

::Flandre.resetActorBattleState <- function( _actor )
{
	if (_actor == null || !::Flandre.isFlandreActor(_actor)) return;

	try
	{
		local skills = _actor.getSkills();
		if (skills != null && skills.hasSkill(::Flandre.Config.ReactionEffectID))
		{
			skills.removeByID(::Flandre.Config.ReactionEffectID);
		}
	}
	catch (e) {}

	try { _actor.getFlags().set("remilia.skin", ::Flandre.SkinKeyP1); }
	catch (e2) {}

	try { if ("refreshSkills" in ::Flandre) ::Flandre.refreshSkills(_actor); }
	catch (e3) {}

	try { if ("applyPhaseSkin" in ::Flandre) ::Flandre.applyPhaseSkin(_actor); }
	catch (e4) {}

	try { _actor.getSkills().update(); }
	catch (e5) {}
};

::Flandre.enterPhase <- function( _phase )
{
	if (_phase <= ::Flandre.Battle.Phase) return;

	::Flandre.Battle.Phase = _phase;

	local actor = ::Flandre.getFlandreOnField();
	if (actor == null) return;

	try
	{
		::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(actor) + "The destructive impulse is starting to get out of control!");
	}
	catch (e) {}

	// 技能重算解锁；棋子通过切换 skin flag 换成二阶段立绘（不包装任何函数）
	try { ::Flandre.refreshSkills(actor); } catch (e) {}
	try { if ("applyPhaseSkin" in ::Flandre) ::Flandre.applyPhaseSkin(actor); } catch (e) {}
	try { actor.getSkills().update(); } catch (e) {}
};

// 击杀计数。任意击杀都算——穿甲持械的普通攻击同样有效。
::Flandre.addKill <- function( _killer )
{
	if (_killer == null || !::Flandre.isFlandreActor(_killer)) return;

	::Flandre.Battle.Kills = ::Flandre.Battle.Kills + 1;

	if (::Flandre.Battle.Kills >= ::Flandre.Config.PhaseTwoKills)
	{
		::Flandre.enterPhase(::Flandre.Phase.Two);
	}
};

::Flandre.log("phases loaded");
