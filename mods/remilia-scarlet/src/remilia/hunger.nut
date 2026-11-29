// Per-Kindred Hunger. A vampire grows hungrier over time on the world map (built each day by the
// Kindred trait's onNewDay) and sates it by killing in combat. Rising Hunger weakens the Kindred
// (a scaling penalty to the trait's all-stat bonus, applied in the trait's onUpdate); at maximum
// Hunger the Kindred frenzies (handled separately). Stored as a per-actor flag so it serialises.

::Remilia.HungerFlag <- "remilia.hunger";
// Days this Kindred has existed since being turned. Counted up by one each world day in
// processHungerDay (never read from ::World.getTime, so a combat Embrace can't corrupt it), and
// used to escalate the Hunger rate per individual. Unset = 0 (a freshly-turned Kindred).
::Remilia.AgeDaysFlag <- "remilia.age_days";

::Remilia.getKindredAgeDays <- function( _actor )
{
	if (_actor == null) return 0;
	try { return _actor.getFlags().getAsInt(::Remilia.AgeDaysFlag); }
	catch (e) { return 0; }
};

::Remilia.getHunger <- function( _actor )
{
	if (_actor == null) return 0;
	try { return _actor.getFlags().getAsInt(::Remilia.HungerFlag); }
	catch (e) { return 0; }
};

::Remilia.setHunger <- function( _actor, _value )
{
	if (_actor == null) return;
	local v = _value;
	if (v < 0) v = 0;
	if (v > ::Remilia.Config.HungerMax) v = ::Remilia.Config.HungerMax;
	try { _actor.getFlags().set(::Remilia.HungerFlag, v); } catch (e) {}
};

::Remilia.addHunger <- function( _actor, _delta )
{
	::Remilia.setHunger(_actor, ::Remilia.getHunger(_actor) + _delta);
};

::Remilia.isHungerKindred <- function( _actor )
{
	if (_actor == null) return false;
	try { if (!::Remilia.isKindred(_actor)) return false; } catch (e) { return false; }
	return ::Remilia.getKindredRank(_actor) >= 2;
};

// Feeding: killing sates Hunger (lowers it).
::Remilia.feedKindred <- function( _actor, _amount )
{
	if (!::Remilia.isHungerKindred(_actor)) return;
	::Remilia.addHunger(_actor, -_amount);
};

::Remilia.feedAllKindred <- function( _amount )
{
	try
	{
		foreach( bro in ::World.getPlayerRoster().getAll() )
		{
			if (bro != null && ::Remilia.isHungerKindred(bro))
			{
				::Remilia.feedKindred(bro, _amount);
			}
		}
	}
	catch (e) { ::Remilia.log("feedAllKindred error: " + e); }
};

// Give a newly-turned Kindred its starting Hunger.
::Remilia.initHunger <- function( _actor )
{
	if (!::Remilia.isHungerKindred(_actor))
	{
		::Remilia.setHunger(_actor, 0);
		return;
	}

	local start = ::Remilia.Config.HungerStart;
	// TEMP debug: every Kindred (origin + turned) starts starving, so frenzy is testable at once.
	try { if (::Remilia.Config.DebugStartMaxHunger) start = ::Remilia.Config.HungerMax; } catch (e) {}
	::Remilia.setHunger(_actor, start);
};

// A LIVING roster Kindred with this id (string), or null. Used to walk the sire lineage - a dead
// Kindred is not a valid link (its childer get re-parented to its own sire on death anyway).
::Remilia.getKindredById <- function( _id )
{
	local want = "" + _id;
	try
	{
		foreach( bro in ::World.getPlayerRoster().getAll() )
		{
			if (bro != null && ("" + bro.getID()) == want)
			{
				try { if (!bro.isAlive()) return null; } catch (e2) {}
				return bro;
			}
		}
	}
	catch (e) {}
	return null;
};

// Generations from _descendant UP to _ancestor along the SireFlag chain (1 = direct childe),
// or 0 if _descendant is not descended from _ancestor.
::Remilia.getAncestorDistance <- function( _ancestor, _descendant )
{
	local ancId = "" + _ancestor.getID();
	local cur = _descendant;
	local dist = 0;

	for( local guard = 0; guard < 30 && cur != null; guard = ++guard )
	{
		local sireId = "";
		try { sireId = "" + cur.getFlags().get(::Remilia.SireFlag); } catch (e) { break; }
		if (sireId == "" || sireId == "false" || sireId == "null") return 0;   // no sire recorded

		dist++;
		if (sireId == ancId) return dist;
		cur = ::Remilia.getKindredById(sireId);
	}

	return 0;
};

::Remilia.getLivingKindredByRank <- function( _rank )
{
	local out = [];

	try
	{
		foreach( bro in ::World.getPlayerRoster().getAll() )
		{
			if (bro == null) continue;
			try { if (!bro.isAlive()) continue; } catch (e2) {}
			if (!::Remilia.isKindred(bro)) continue;
			if (::Remilia.getKindredRank(bro) == _rank) out.push(bro);
		}
	}
	catch (e) {}

	return out;
};

::Remilia.hasLivingKindredRank <- function( _rank )
{
	return ::Remilia.getLivingKindredByRank(_rank).len() > 0;
};

// Generation-wide Hunger/day reduction: all Kindred of rank N benefit from living Kindred of
// rank N+1. No parent-node traversal is used here.
::Remilia.getGenerationHungerReduction <- function( _actor )
{
	local total = 0.0;
	if (!::Remilia.isHungerKindred(_actor)) return total;

	try
	{
		local nextRank = ::Remilia.getKindredRank(_actor) + 1;
		foreach( child in ::Remilia.getLivingKindredByRank(nextRank) )
		{
			if (::Remilia.getHunger(child) < ::Remilia.Config.HungerSevereAt)   // 健康后代(<50)才提供缓解
			{
				total += ::Remilia.Config.HungerSireReduction;
			}
		}
	}
	catch (e) {}

	return total;
};

// Each next-generation Kindred in Blood-Frenzy state (>= HungerFrenzyAt) ADDS to its sire's daily
// hunger. 重度渴血症 (50-70) childer give neither relief nor penalty.
::Remilia.getGenerationFrenzyPenalty <- function( _actor )
{
	local total = 0.0;
	if (!::Remilia.isHungerKindred(_actor)) return total;
	try
	{
		local nextRank = ::Remilia.getKindredRank(_actor) + 1;
		foreach( child in ::Remilia.getLivingKindredByRank(nextRank) )
		{
			if (::Remilia.getHunger(child) >= ::Remilia.Config.HungerFrenzyAt)
			{
				total += ::Remilia.Config.HungerFrenzyChildPenalty;
			}
		}
	}
	catch (e) {}
	return total;
};

// Backward-compatible name used by older tooltip code.
::Remilia.getLineageHungerReduction <- function( _actor )
{
	return ::Remilia.getGenerationHungerReduction(_actor);
};

::Remilia.getGenerationResponsibilityBurden <- function( _actor )
{
	local total = 0.0;
	if (!::Remilia.isHungerKindred(_actor)) return total;

	try
	{
		local nextRank = ::Remilia.getKindredRank(_actor) + 1;
		local nextGeneration = ::Remilia.getLivingKindredByRank(nextRank);
		if (nextGeneration.len() == 0) return total;

		foreach( bro in nextGeneration )
		{
			if (::Remilia.getHunger(bro) >= ::Remilia.Config.HungerFrenzyAt) total += ::Remilia.Config.ResponsibilityFrenzied;
		}
	}
	catch (e) {}

	return total;
};

::Remilia.getHungerMeleeSkillBonus <- function( _actor )
{
	if (!::Remilia.isHungerKindred(_actor)) return 0;
	local h = ::Remilia.getHunger(_actor);
	if (h >= ::Remilia.Config.HungerSevereAt) return ::Remilia.Config.HungerSevereMeleeSkill;
	if (h < ::Remilia.Config.HungerSatedBelow) return ::Remilia.Config.HungerSatedMeleeSkill;
	return 0;
};

::Remilia.getHungerMeleeDamageMult <- function( _actor )
{
	if (!::Remilia.isHungerKindred(_actor)) return 1.0;
	local h = ::Remilia.getHunger(_actor);
	local c = ::Remilia.Config;
	if (h >= c.HungerSevereFrenzyAt) return c.HungerSevereFrenzyMeleeDamageMult;
	if (h >= c.HungerFrenzyAt) return c.HungerFrenzyMeleeDamageMult;
	if (h >= c.HungerSevereAt) return c.HungerSevereMeleeDamageMult;
	if (h >= c.HungerSatedBelow) return c.HungerHungryMeleeDamageMult;
	return c.HungerSatedMeleeDamageMult;
};

// Hunger gained per day: base scales UP with rank (lower Kindred hunger faster), minus the
// lineage reduction (siring childer slows you down), floored at HungerPerDayMin, rounded to a
// whole number.
// Base daily hunger by generation, before supply / burden adjustments.
::Remilia.getHungerBaseRate <- function( _actor )
{
	if (!::Remilia.isHungerKindred(_actor)) return 0;
	local rank = ::Remilia.getKindredRank(_actor);
	if (rank <= 2) return ::Remilia.Config.HungerPerDayGen2;
	if (rank <= 4) return ::Remilia.Config.HungerPerDayGen34;
	return ::Remilia.Config.HungerPerDayGen5plus;
};

::Remilia.getHungerPerDay <- function( _actor )
{
	if (!::Remilia.isHungerKindred(_actor)) return 0;

	local rate = ::Remilia.getHungerBaseRate(_actor) - ::Remilia.getGenerationHungerReduction(_actor) + ::Remilia.getGenerationFrenzyPenalty(_actor);

	if (rate < ::Remilia.Config.HungerPerDayMin) rate = ::Remilia.Config.HungerPerDayMin;
	return ::Math.floor(rate + 0.5);
};

// One day's Hunger processing on the world map: gain (rank-scaled) Hunger, and while Starving+
// the body withers (lose a % of max Hitpoints, floored at 1 - starvation weakens but doesn't
// outright kill on the map; a starved Kindred is easy prey in the next fight).
::Remilia.processHungerDay <- function( _actor )
{
	if (_actor == null) return;
	if (!::Remilia.isHungerKindred(_actor))
	{
		::Remilia.setHunger(_actor, 0);
		return;
	}

	::Remilia.addHunger(_actor, ::Remilia.getHungerPerDay(_actor));

	// Age this Kindred by one day (after the rate above, so the turning day itself counts as age 0).
	try { _actor.getFlags().set(::Remilia.AgeDaysFlag, ::Remilia.getKindredAgeDays(_actor) + 1); } catch (e) {}

	// 心情与生命流逝惩罚已移除（为可控的血狂流派留出空间）。

	// Count down any Responsibility grief this Kindred is carrying.
	try { if ("tickGrief" in ::Remilia) ::Remilia.tickGrief(_actor); } catch (e) {}
};

// Stat penalty from Hunger, applied in STEPS at each state (subtracted from the Kindred stat
// bonus; the net can go negative when starving).
::Remilia.getHungerPenalty <- function( _actor )
{
	return 0;   // legacy hook; hunger's combat effect is the melee skill/damage rules above
};

// Is this Kindred at maximum Hunger (frenzy threshold)?
::Remilia.isFrenzied <- function( _actor )
{
	if (!::Remilia.isHungerKindred(_actor)) return false;
	return ::Remilia.getHunger(_actor) >= ::Remilia.Config.HungerFrenzyAt;
};

::Remilia.FrenzyEffectID <- "effects.remilia_frenzy";

// Should this Kindred frenzy right now? Max Hunger AND no higher-ranked Kindred present to
// keep it in line (the elder-suppression rule). The First Kindred has mastered her own hunger
// and never loses control.
::Remilia.shouldFrenzy <- function( _actor )
{
	if (::Remilia.getKindredRank(_actor) <= 1) return false;
	local h = ::Remilia.getHunger(_actor);
	if (h < ::Remilia.Config.HungerFrenzyAt) return false;
	if (h >= ::Remilia.Config.HungerSevereFrenzyAt) return true;
	if (::Remilia.hasHigherKindredOnField(_actor)) return false;
	return true;
};

// Apply the Blood Frenzy to a Kindred if it should frenzy and isn't already.
::Remilia.tryApplyFrenzy <- function( _actor )
{
	try
	{
		if (_actor == null || !_actor.isAlive()) return;
		if (!::Remilia.shouldFrenzy(_actor)) return;
		if (_actor.getSkills().hasSkill(::Remilia.FrenzyEffectID)) return;
		_actor.getSkills().add(::new(::Remilia.Config.FrenzyEffectScript));
	}
	catch (e) { ::Remilia.log("tryApplyFrenzy error: " + e); }
};

// 饱足 / 饥渴 / 濒临失控 / 血狂, for display.
::Remilia.getHungerStateName <- function( _hunger )
{
	local c = ::Remilia.Config;
	if (_hunger >= c.HungerSevereFrenzyAt) return "Severe blood madness";
	if (_hunger >= c.HungerFrenzyAt) return "blood madness";
	if (_hunger >= c.HungerSevereAt) return "severe thirst";
	if (_hunger >= c.HungerSatedBelow) return "Blood thirst";
	return "satiated";
};

// Colour for the Hunger readout by state (darker tones - easier to read on the tooltip).
::Remilia.getHungerColor <- function( _hunger )
{
	local c = ::Remilia.Config;
	if (_hunger >= c.HungerFrenzyAt) return "#a81f2b";   // deep red (血狂+)
	if (_hunger >= c.HungerSevereAt) return "#a8341f";   // red-orange (重度渴血症)
	if (_hunger >= c.HungerSatedBelow) return "#a86a12"; // deep amber (渴血症)
	return "#3f7a30";                                    // deep green (饱足)
};

