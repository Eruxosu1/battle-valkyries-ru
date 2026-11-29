// 濒死反应 —— 芙兰的保命机制。
//
// 与大小姐的七重奏方向相反：七重奏是防守型（减伤 50% + 锁士气），
// 濒死反应是进攻型（追击 + 双倍主动 + 吸血提到 100%），没有减伤。
//
// 从 pre-damage hook 触发，让触发那一击就吃到效果——这个时机大小姐已经踩通。

::Flandre.hasReaction <- function( _actor )
{
	if (_actor == null) return false;
	try { return _actor.getSkills().hasSkill(::Flandre.Config.ReactionEffectID); }
	catch (e) { return false; }
};

::Flandre.shouldTriggerReaction <- function( _actor, _hitInfo = null )
{
	if (_actor == null || !::Flandre.isFlandreActor(_actor) || ::Flandre.hasReaction(_actor))
	{
		return false;
	}

	try { if (!_actor.isAlive() || _actor.isDying()) return false; } catch (e) { return false; }

	local maxHP = 0;
	local hp = 0;
	try { maxHP = _actor.getHitpointsMax(); hp = _actor.getHitpoints(); }
	catch (e) { return false; }

	if (maxHP <= 0) return false;

	local threshold = maxHP * ::Flandre.Config.ReactionThreshold;
	if (hp <= threshold) return true;

	// 把这一击的预估伤害也算进去，让触发的那一击本身就享受到效果
	local incoming = 0;
	try { if (_hitInfo != null) incoming = _hitInfo.DamageRegular; } catch (e) {}
	return incoming > 0 && hp - incoming <= threshold;
};

::Flandre.triggerReaction <- function( _actor )
{
	if (_actor == null || ::Flandre.hasReaction(_actor)) return false;

	try
	{
		local effect = ::new(::Flandre.Config.ReactionEffectScript);
		_actor.getSkills().add(effect);
	}
	catch (e)
	{
		::Flandre.log("triggerReaction add error: " + e);
		return false;
	}

	try
	{
		if (::Remilia.isActorTakingTurn(_actor))
		{
			_actor.setActionPoints(_actor.m.ActionPoints + ::Flandre.Config.ReactionActionPointBonus);
		}
	}
	catch (e) {}

	try
	{
		::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(_actor) + "I can't hold back that urge anymore!");
	}
	catch (e) {}

	// 还在一阶段的话直接跳到二阶段
	try
	{
		if (::Flandre.getPhase() < ::Flandre.Phase.Two)
		{
			::Flandre.enterPhase(::Flandre.Phase.Two);
		}
	}
	catch (e) {}

	// 换成金眼立绘。必须在 enterPhase 之后再调一次：
	// 如果她本来就已经在二阶段，enterPhase 会因为「阶段没变」直接 return，不会刷新棋子，
	// 那样金眼就永远换不上。这里无条件再刷一次。
	try { if ("applyPhaseSkin" in ::Flandre) ::Flandre.applyPhaseSkin(_actor); } catch (e) {}

	try { _actor.getSkills().update(); } catch (e) {}

	return true;
};

::Flandre.applyReactionPreDamage <- function( _actor, _hitInfo )
{
	if (::Flandre.shouldTriggerReaction(_actor, _hitInfo))
	{
		::Flandre.triggerReaction(_actor);
	}
};

// ---- 追击 ----
//
// 濒死反应期间，每次「主动攻击」后额外进行一次无消耗攻击。
//
// 递归保护（三条硬规则，缺一个都会死循环）：
//   1. 追击本身不再触发追击
//   2. 追击不触发反击
//   3. 反击不触发追击
// 两个标志位都在这里声明。IsCountering 由 hooks/counter.nut 使用，
// 但必须在这里先声明——canFollowUp 会读它，而 reaction.nut 比 counter.nut 先加载。
::Flandre.IsFollowUp <- false;
::Flandre.IsCountering <- false;

::Flandre.canFollowUp <- function( _user )
{
	if (::Flandre.IsFollowUp) return false;                    // 规则 1
	if (::Flandre.IsCountering) return false;                  // 规则 3
	if (_user == null || !::Flandre.isFlandreActor(_user)) return false;
	if (!::Flandre.hasReaction(_user)) return false;

	try { if (!_user.isAlive() || _user.isDying()) return false; } catch (e) { return false; }

	return true;
};

// _fn 是一个无参闭包，内部执行一次完整的技能效果。
::Flandre.doFollowUp <- function( _user, _fn )
{
	if (!::Flandre.canFollowUp(_user)) return;

	::Flandre.IsFollowUp = true;

	try
	{
		::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(_user) + "The impulse brought out the pursuit!");
	}
	catch (e) {}

	try { _fn(); }
	catch (e) { ::Flandre.log("doFollowUp error: " + e); }

	::Flandre.IsFollowUp = false;
};

::Flandre.log("reaction loaded");
