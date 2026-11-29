// Responsibility: an elder Kindred bears the weight of the descendants they made. While a Kindred
// of their line is Starving or Frenzied - or dies in that state - the elder is burdened (a flat
// penalty to all attributes plus a combat penalty), applied by the Responsibility trait's onUpdate.
// The burden propagates UP the whole lineage, halved per generation (like the hunger reduction),
// so the direct sire feels it fully and higher ancestors a fraction. Grief from a death lingers a
// few days. Uses the SireFlag lineage helpers in hunger.nut (getAncestorDistance, getKindredById).

::Remilia.GriefAmountFlag <- "remilia.grief_amount";
::Remilia.GriefDaysFlag <- "remilia.grief_days";   // days of grief remaining

// Currently-active grief on _actor (0 once the days have run out). Uses a days-left counter
// decremented each world day (tickGrief) rather than a world-day timestamp, so it works whether
// the grief was inflicted in combat or on the map.
::Remilia.getActiveGrief <- function( _actor )
{
	try
	{
		if (_actor.getFlags().getAsInt(::Remilia.GriefDaysFlag) <= 0) return 0;
		return _actor.getFlags().getAsInt(::Remilia.GriefAmountFlag);
	}
	catch (e) { return 0; }
};

// Count down one day of grief (called from the daily hunger tick); clears it when it runs out.
::Remilia.tickGrief <- function( _actor )
{
	try
	{
		local d = _actor.getFlags().getAsInt(::Remilia.GriefDaysFlag);
		if (d <= 0) return;
		d--;
		_actor.getFlags().set(::Remilia.GriefDaysFlag, d);
		if (d <= 0) _actor.getFlags().set(::Remilia.GriefAmountFlag, 0);
	}
	catch (e) {}
};

// The ONGOING burden on _actor from the next generation as a whole. Parent-node lineage is no
// longer used for burden; rank N looks only at living rank N+1 Kindred. Does NOT include grief.
::Remilia.getResponsibilityOngoing <- function( _actor )
{
	try { return ::Remilia.getGenerationResponsibilityBurden(_actor); }
	catch (e) { return 0.0; }
};

// How many living descendants of _actor are suffering: { total, frenzied, starving }.
::Remilia.getSufferingDescendants <- function( _actor )
{
	local out = { total = 0, frenzied = 0, starving = 0 };
	if (_actor == null) return out;

	try
	{
		foreach( bro in ::World.getPlayerRoster().getAll() )
		{
			if (bro == null) continue;
			try { if (!bro.isAlive()) continue; } catch (e2) {}
			if (!::Remilia.isKindred(bro)) continue;
			if (bro.getID() == _actor.getID()) continue;
			if (::Remilia.getKindredRank(bro) != ::Remilia.getKindredRank(_actor) + 1) continue;

			if (::Remilia.isFrenzied(bro)) { out.total++; out.frenzied++; }
			else if (::Remilia.getHunger(bro) >= ::Remilia.Config.HungerStarving) { out.total++; out.starving++; }
		}
	}
	catch (e) {}

	return out;
};

// Total Responsibility burden: ongoing (suffering descendants) + active grief.
::Remilia.getResponsibilityBurden <- function( _actor )
{
	return ::Remilia.getResponsibilityOngoing(_actor) + ::Remilia.getActiveGrief(_actor);
};

// When a Kindred dies while suffering, grieve the previous generation as a whole. Remilia is
// exempt, so rank 2 deaths do not burden her.
::Remilia.applyGriefToAncestors <- function( _deadChilde )
{
	try
	{
		if (_deadChilde == null || !::Remilia.isHungerKindred(_deadChilde)) return;
		local h = ::Remilia.getHunger(_deadChilde);
		if (h < ::Remilia.Config.HungerStarving) return;

		local previousRank = ::Remilia.getKindredRank(_deadChilde) - 1;
		if (previousRank < 2) return;
		local g = ::Remilia.Config.ResponsibilityGrief;

		foreach( sire in ::Remilia.getLivingKindredByRank(previousRank) )
		{
			if (g > 0)
			{
				local existing = ::Remilia.getActiveGrief(sire);
				try
				{
					sire.getFlags().set(::Remilia.GriefAmountFlag, existing + g);
					sire.getFlags().set(::Remilia.GriefDaysFlag, ::Remilia.Config.ResponsibilityGriefDays);
				}
				catch (e) {}
			}
		}
	}
	catch (e) { ::Remilia.log("applyGriefToAncestors error: " + e); }
};

