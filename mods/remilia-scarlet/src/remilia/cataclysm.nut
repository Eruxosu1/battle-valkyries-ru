// Remilia-only last-stand form. It is triggered from the pre-damage hook so the
// threshold-crossing hit is reduced by the newly-added status effect.

::Remilia.hasCataclysm <- function( _actor )
{
	if (_actor == null)
	{
		return false;
	}

	try
	{
		return _actor.getSkills().hasSkill(::Remilia.Config.CataclysmEffectID);
	}
	catch (e)
	{
		return false;
	}
};

// 七重奏常驻信息面板：只给蕾米莉亚本人，不给其他血裔。
// 纯展示，让玩家在没触发时也能看到触发条件、离阈值还有多远、以及触发后的效果。
// 它是 IsSerialized=false，读档会掉，所以 reapplyKindredSkills 里也要调一次。
::Remilia.refreshSeptetInfo <- function( _actor )
{
	if (_actor == null) return;

	try
	{
		if (!::Remilia.isRemiliaActor(_actor)) return;
		if (_actor.getSkills().hasSkill("effects.remilia_septet_info")) return;

		_actor.getSkills().add(::new("scripts/skills/effects/remilia_septet_info_effect"));
		_actor.getSkills().update();
		::Remilia.log("septet info panel attached");
	}
	catch (e) { ::Remilia.log("refreshSeptetInfo error: " + e); }
};

::Remilia.forceCataclysmMorale <- function( _actor )
{
	if (_actor == null || !::Remilia.hasCataclysm(_actor))
	{
		return;
	}

	try
	{
		if (_actor.getMoraleState() == ::Const.MoraleState.Ignore)
		{
			return;
		}
	}
	catch (e) {}

	try
	{
		_actor.setMoraleState(::Const.MoraleState.Confident);
	}
	catch (e1)
	{
		try { _actor.m.MoraleState = ::Const.MoraleState.Confident; } catch (e2) {}
	}

	try { _actor.setDirty(true); } catch (e3) {}
};

::Remilia.getCataclysmIncomingEstimate <- function( _hitInfo )
{
	if (_hitInfo == null)
	{
		return 0;
	}

	local dmg = 0;
	try { dmg = _hitInfo.DamageRegular; } catch (e) { dmg = 0; }
	return dmg > 0 ? dmg : 0;
};

::Remilia.shouldTriggerCataclysm <- function( _actor, _hitInfo = null )
{
	if (_actor == null || !::Remilia.isRemiliaActor(_actor) || ::Remilia.hasCataclysm(_actor))
	{
		return false;
	}

	try { if (!_actor.isAlive() || _actor.isDying()) return false; } catch (e) {}

	local maxHP = 0;
	local hp = 0;
	try
	{
		maxHP = _actor.getHitpointsMax();
		hp = _actor.getHitpoints();
	}
	catch (e)
	{
		return false;
	}

	if (maxHP <= 0)
	{
		return false;
	}

	local threshold = maxHP * ::Remilia.Config.CataclysmThreshold;
	if (hp <= threshold)
	{
		return true;
	}

	local incoming = ::Remilia.getCataclysmIncomingEstimate(_hitInfo);
	return incoming > 0 && hp - incoming <= threshold;
};

::Remilia.triggerCataclysm <- function( _actor )
{
	if (_actor == null || ::Remilia.hasCataclysm(_actor))
	{
		return false;
	}

	local effect = ::Remilia.applyEffectByScript(_actor, ::Remilia.Config.CataclysmEffectScript);
	if (effect == null)
	{
		::Remilia.log("cataclysm add effect failed: " + ::Remilia.Config.CataclysmEffectScript);
		return false;
	}

	try
	{
		if (::Remilia.isActorTakingTurn(_actor))
		{
			_actor.setActionPoints(_actor.m.ActionPoints + ::Remilia.Config.CataclysmActionPointBonus);
		}
	}
	catch (e) {}

	try
	{
		::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(_actor) + " played Septet for a Dead Princess!");
	}
	catch (e) {}

	try { ::Remilia.forceCataclysmMorale(_actor); } catch (e) {}

	try
	{
		if ("refreshSkinForActor" in ::Remilia)
		{
			::Remilia.refreshSkinForActor(_actor, true);
		}
	}
	catch (e) {}

	try
	{
		if ("applyCataclysmEyesToActor" in ::Remilia)
		{
			::Remilia.applyCataclysmEyesToActor(_actor);
		}
	}
	catch (e) {}

	return true;
};

::Remilia.applyCataclysmPreDamage <- function( _actor, _hitInfo )
{
	if (::Remilia.shouldTriggerCataclysm(_actor, _hitInfo))
	{
		::Remilia.triggerCataclysm(_actor);
	}
};

// Modern Hooks compares the wrapper's parameter list against the live function and
// refuses to load (::Hooks.error popup: "fewer total parameters") if the wrapper has
// a smaller total. The current actor.nut signature is:
//   checkMorale( _change, _difficulty, _type = Const.MoraleCheckType.Default,
//                _showIconBeforeMoraleIcon = "", _noNewLine = false )
// so the wrapper MUST declare all five parameters (2 required + 3 optional) and forward
// every one of them to __original.
::Remilia.MH.hook("scripts/entity/tactical/actor", function(q) {
	q.onTurnStart = @(__original) function()
	{
		__original();

		// Some damage sources can leave an actor below the threshold outside the
		// normal attack path. Reconcile current HP at the next turn so Septet cannot
		// remain untriggered merely because that path was bypassed.
		try
		{
			if (::Remilia.shouldTriggerCataclysm(this, null))
			{
				::Remilia.triggerCataclysm(this);
			}
		}
		catch (e) {}
	}

	q.checkMorale = @(__original) function( _change, _difficulty, _type = ::Const.MoraleCheckType.Default, _showIconBeforeMoraleIcon = "", _noNewLine = false )
	{
		try
		{
			if (::Remilia.hasCataclysm(this))
			{
				// Seven-Movement lock: keep Remilia Confident and swallow the morale check
				// for the rest of the battle. Returning false = "no morale change occurred",
				// matching vanilla's "resisted the change" convention.
				::Remilia.forceCataclysmMorale(this);
				return false;
			}
		}
		catch (e) {}

		return __original(_change, _difficulty, _type, _showIconBeforeMoraleIcon, _noNewLine);
	}
});
