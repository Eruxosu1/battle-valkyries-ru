::Remilia.Phase <- {
	Young = 0,
	New = 1,
	Red = 2
};

::Remilia.Battle.Phase <- 0;
::Remilia.Battle.LifetimeBlood <- 0;
::Remilia.Battle.RedEnteredRound <- 0;
::Remilia.Battle.RedEntryID <- 0;
::Remilia.Battle.RedBoostAppliedID <- 0;

::Remilia.getPhaseName <- function( _phase )
{
	if (_phase >= ::Remilia.Phase.Red) return "Red Moon";
	if (_phase >= ::Remilia.Phase.New) return "New Moon";
	return "Young Moon";
};

::Remilia.getPhase <- function()
{
	return ::Remilia.Battle.Phase;
};

::Remilia.getLifetimeBlood <- function()
{
	return ::Remilia.Battle.LifetimeBlood;
};

::Remilia.addLifetimeBlood <- function( _delta )
{
	if (_delta <= 0) return;
	::Remilia.Battle.LifetimeBlood += _delta;
	::Remilia.refreshAllRemiliaPhases();
};

::Remilia.resetPhases <- function()
{
	::Remilia.Battle.Phase = ::Remilia.Phase.Young;
	::Remilia.Battle.LifetimeBlood = 0;
	::Remilia.Battle.RedEnteredRound = 0;
	::Remilia.Battle.RedEntryID = 0;
	::Remilia.Battle.RedBoostAppliedID = 0;
};

::Remilia.isRemiliaActor <- function( _actor )
{
	if (_actor == null || !::Remilia.isKindred(_actor)) return false;
	try { return ::Remilia.getKindredRank(_actor) == ::Remilia.Config.RemiliaRank; }
	catch (e) { return false; }
};

::Remilia.getRemiliaOnField <- function()
{
	try
	{
		foreach( instances in ::Tactical.Entities.getAllInstances() )
		{
			foreach( actor in instances )
			{
				if (actor != null && actor.isAlive() && ::Remilia.isRemiliaActor(actor))
				{
					return actor;
				}
			}
		}
	}
	catch (e) {}
	return null;
};

::Remilia.countLivingKindredOnField <- function()
{
	local count = 0;
	try
	{
		foreach( instances in ::Tactical.Entities.getAllInstances() )
		{
			foreach( actor in instances )
			{
				if (actor != null && actor.isAlive() && !actor.isDying() && ::Remilia.isKindred(actor))
				{
					count++;
				}
			}
		}
	}
	catch (e) {}
	return count;
};

// Strip the default unarmed actives (徒手攻击 / 擒抱 / 踢击) from Remilia - she fights through
// Blood Arts, not fists. ID-based first, then a name-based fallback in case IDs differ.
::Remilia.removeUnarmedSkills <- function( _actor )
{
	if (_actor == null) return;
	try
	{
		local sc = _actor.getSkills();
		foreach( id in ["actives.hand_to_hand", "actives.legend_kick", "actives.legend_grapple"] )
		{
			try { if (sc.hasSkill(id)) sc.removeByID(id); } catch (e) {}
		}
		try
		{
			local victims = [];
			foreach( sk in sc.m.Skills )
			{
				if (sk == null) continue;
				local nm = "";
				try { nm = sk.getName(); } catch (e) {}
				if (nm == "Unarmed attack" || nm == "grapple" || nm == "kick")
				{
					try { victims.push(sk.getID()); } catch (e) {}
				}
			}
			foreach( vid in victims ) { try { sc.removeByID(vid); } catch (e) {} }
		}
		catch (e) {}
	}
	catch (e) {}
};

// First Kindred war-host: +1 max AP for every 2 living Kindred on the field, with no extra cap.
::Remilia.getFieldKindredApBonus <- function()
{
	return ::Math.floor(::Remilia.countLivingKindredOnField() / 2);
};

::Remilia.isActorTakingTurn <- function( _actor )
{
	if (_actor == null)
	{
		return false;
	}

	try
	{
		local active = ::Tactical.TurnSequenceBar.getActiveEntity();
		return active != null && active.getID() == _actor.getID();
	}
	catch (e)
	{
		return false;
	}
};

::Remilia.applyRedMoonEntryBoost <- function( _actor )
{
	if (_actor == null || ::Remilia.Battle.RedBoostAppliedID == ::Remilia.Battle.RedEntryID)
	{
		return;
	}

	try { _actor.setFatigue(0); } catch (e) {}
	try { _actor.setActionPoints(::Remilia.Config.RedMoonActionPoints + ::Remilia.getFieldKindredApBonus()); } catch (e) {}
	try { _actor.m.InitiativeForTurn += ::Remilia.Config.RedMoonInitiativeBonus; } catch (e) {}
	::Remilia.Battle.RedBoostAppliedID = ::Remilia.Battle.RedEntryID;
};

::Remilia.getDesiredPhase <- function()
{
	local blood = ::Remilia.getLifetimeBlood();
	if (blood >= ::Remilia.Config.RedMoonThreshold) return ::Remilia.Phase.Red;
	if (blood >= ::Remilia.Config.NewMoonThreshold) return ::Remilia.Phase.New;
	return ::Remilia.Phase.Young;
};

::Remilia.enterPhase <- function( _phase )
{
	if (_phase == ::Remilia.Battle.Phase) return;
	::Remilia.Battle.Phase = _phase;

	local actor = null;
	if (_phase == ::Remilia.Phase.Red)
	{
		::Remilia.Battle.RedEnteredRound = ::Time.getRound();
		::Remilia.Battle.RedEntryID += 1;
		::Remilia.Battle.RedBoostAppliedID = 0;
		actor = ::Remilia.getRemiliaOnField();
	}

	::Remilia.refreshAllRemiliaPhases();

	if (_phase == ::Remilia.Phase.Red && ::Remilia.isActorTakingTurn(actor))
	{
		::Remilia.applyRedMoonEntryBoost(actor);
	}
};

::Remilia.refreshAllRemiliaPhases <- function()
{
	local desired = ::Remilia.getDesiredPhase();
	if (desired > ::Remilia.Battle.Phase)
	{
		::Remilia.enterPhase(desired);
		return;
	}

	try
	{
		foreach( bro in ::World.getPlayerRoster().getAll() )
		{
			if (bro != null && ::Remilia.isKindred(bro))
			{
				::Remilia.refreshPhaseSkills(bro);
			}
		}
	}
	catch (e) {}

	try
	{
		foreach( instances in ::Tactical.Entities.getAllInstances() )
		{
			foreach( actor in instances )
			{
				if (actor != null && actor.isAlive() && ::Remilia.isKindred(actor))
				{
					::Remilia.refreshPhaseSkills(actor);
				}
			}
		}
	}
	catch (e) {}
};

::Remilia.clearRemiliaActives <- function( _actor )
{
	local ids = [
		"actives.remilia_VampireSting",
		"actives.remilia_BloodMark",
		"actives.remilia_BloodBat",
		"actives.remilia_BloodRiver",
		"actives.remilia_ForeverScarlet",
		"actives.remilia_RedMoonArrival",
		"actives.remilia_Gungnir",
		"actives.remilia_NightlessCastle"
	];

	foreach( id in ids )
	{
		try { if (_actor.getSkills().hasSkill(id)) _actor.getSkills().removeByID(id); } catch (e) {}
	}
};

::Remilia.refreshPhaseEffects <- function( _actor )
{
	if (_actor == null) return;

	try
	{
		local skills = _actor.getSkills();
		local isMain = ::Remilia.isRemiliaActor(_actor);
		local phase = ::Remilia.getPhase();

		if (isMain && phase >= ::Remilia.Phase.New)
		{
			if (!skills.hasSkill("effects.remilia_new_moon"))
			{
				skills.add(::new("scripts/skills/effects/remilia_new_moon_effect"));
			}
		}
		else if (skills.hasSkill("effects.remilia_new_moon"))
		{
			skills.removeByID("effects.remilia_new_moon");
		}

		if (isMain && phase >= ::Remilia.Phase.Red)
		{
			if (!skills.hasSkill("effects.remilia_red_moon"))
			{
				skills.add(::new("scripts/skills/effects/remilia_red_moon_effect"));
			}
		}
		else if (skills.hasSkill("effects.remilia_red_moon"))
		{
			skills.removeByID("effects.remilia_red_moon");
		}

		skills.update();
	}
	catch (e) { ::Remilia.log("refreshPhaseEffects error: " + e); }
};

::Remilia.refreshPhaseSkills <- function( _actor )
{
	if (_actor == null || !::Remilia.isKindred(_actor)) return;

	try
	{
		local skills = _actor.getSkills();
		if (::Remilia.isBloodBagActor(_actor))
		{
			::Remilia.clearRemiliaActives(_actor);
			try { if (skills.hasSkill("actives.remilia_vampire_fork")) skills.removeByID("actives.remilia_vampire_fork"); } catch (e) {}
			try { if (skills.hasSkill("actives.remilia_embrace")) skills.removeByID("actives.remilia_embrace"); } catch (e2) {}
			try { if (skills.hasSkill("actives.remilia_blood_bag")) skills.removeByID("actives.remilia_blood_bag"); } catch (e3) {}
			skills.update();
			return;
		}

		::Remilia.refreshPhaseEffects(_actor);
		::Remilia.clearRemiliaActives(_actor);

		if (::Remilia.isRemiliaActor(_actor))
		{
			if (!skills.hasSkill("special.remilia_jigong_skill"))
			{
				try { skills.add(::new(::Remilia.Config.RemiliaGraceScript)); } catch (e) {}
			}
			if (!skills.hasSkill("special.remilia_pride_skill"))
			{
				try { skills.add(::new(::Remilia.Config.RemiliaPrideScript)); } catch (e) {}
			}

			::Remilia.addArtIfMissing(_actor, "VampireSting");
			::Remilia.addArtIfMissing(_actor, "BloodMark");
			::Remilia.addArtIfMissing(_actor, "BloodBat");
			::Remilia.addArtIfMissing(_actor, "BloodRiver");
			::Remilia.addArtIfMissing(_actor, "ForeverScarlet");
			::Remilia.addArtIfMissing(_actor, "RedMoonArrival");
			::Remilia.addArtIfMissing(_actor, "Gungnir");
			::Remilia.addArtIfMissing(_actor, "NightlessCastle");

			::Remilia.removeUnarmedSkills(_actor);
		}
		else if (!skills.hasSkill("actives.remilia_vampire_fork"))
		{
			try { skills.add(::new(::Remilia.Config.VampireForkScript)); } catch (e) {}
		}

		if (!skills.hasSkill("actives.remilia_embrace"))
		{
			try { skills.add(::new(::Remilia.Config.EmbraceScript)); } catch (e) {}
		}
		if (!skills.hasSkill("actives.remilia_blood_bag"))
		{
			try { skills.add(::new(::Remilia.Config.BloodBagScript)); } catch (e) {}
		}

		skills.update();
		try
		{
			if (::Remilia.isRemiliaActor(_actor) && ("refreshSkinForActor" in ::Remilia))
			{
				::Remilia.refreshSkinForActor(_actor, true);
			}
		}
		catch (e) {}
	}
	catch (e) { ::Remilia.log("refreshPhaseSkills error: " + e); }
};

::Remilia.exitRedMoon <- function( _targetPhase = null )
{
	::Remilia.setPool(0);
	::Remilia.Battle.RedEnteredRound = 0;
	::Remilia.Battle.RedBoostAppliedID = 0;

	if (_targetPhase == ::Remilia.Phase.New)
	{
		::Remilia.Battle.LifetimeBlood = ::Remilia.Config.NewMoonThreshold;
		::Remilia.Battle.Phase = ::Remilia.Phase.New;
	}
	else
	{
		::Remilia.Battle.LifetimeBlood = 0;
		::Remilia.Battle.Phase = ::Remilia.Phase.Young;
	}

	::Remilia.refreshAllRemiliaPhases();
};

::Remilia.onRemiliaTurnStart <- function( _actor )
{
	if (!::Remilia.isRemiliaActor(_actor)) return;
	::Remilia.refreshAllRemiliaPhases();

	if (::Remilia.getPhase() != ::Remilia.Phase.Red) return;
	::Remilia.applyRedMoonEntryBoost(_actor);
};

::Remilia.getPhaseStatBonus <- function()
{
	return 0;
};

::Remilia.getSkillPhaseMult <- function( _user, _phase )
{
	if (!::Remilia.isGraceActive(_user)) return 1.0;

	if (_phase >= ::Remilia.Phase.Red) return ::Remilia.Config.RemiliaSkillBonusRed;
	if (_phase >= ::Remilia.Phase.New) return ::Remilia.Config.RemiliaSkillBonusNew;
	return ::Remilia.Config.RemiliaSkillBonusYoung;
};

::Remilia.applyCustomBleed <- function( _target, _source, _damage, _turns )
{
	if (_target == null || _source == null) return;
	try
	{
		if (_target.getCurrentProperties().IsImmuneToBleeding) return;
	}
	catch (e) {}

	try
	{
		local skills = _target.getSkills();
		local id = "effects.remilia_bleed";
		if (skills.hasSkill(id))
		{
			local effect = skills.getSkillByID(id);
			effect.setStats(_damage, _turns);
			effect.setSource(_source);
		}
		else
		{
			local effect = ::new(::Remilia.Config.BleedScript);
			effect.setStats(_damage, _turns);
			effect.setSource(_source);
			skills.add(effect);
		}
	}
	catch (e) { ::Remilia.log("applyCustomBleed error: " + e); }
};

::Remilia.applyEffectByScript <- function( _target, _script, _setup = null )
{
	if (_target == null) return null;
	try
	{
		local skills = _target.getSkills();
		local effect = ::new(_script);
		local id = null;
		try { id = effect.getID(); } catch (e) {}

		if (id != null && skills.hasSkill(id))
		{
			local existing = skills.getSkillByID(id);
			if (_setup != null) _setup(existing);
			skills.update();
			return existing;
		}

		if (_setup != null) _setup(effect);
		skills.add(effect);
		skills.update();
		return effect;
	}
	catch (e)
	{
		::Remilia.log("applyEffectByScript " + _script + " error: " + e);
	}
	return null;
};
