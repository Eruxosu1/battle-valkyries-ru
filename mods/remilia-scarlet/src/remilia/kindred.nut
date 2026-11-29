// Kindred rank. Stored per-character as a flag (auto-serializes). Rank 1 = First Kindred
// (the strongest, e.g. the protagonist); higher numbers are lesser Kindred turned further down
// the line. The full turning/succession system will manage these later; for now every Remilia
// defaults to First Kindred so Blood Art scaling works.

::Remilia.KindredRankFlag <- "remilia.kindred_rank";

::Remilia.getKindredRank <- function( _actor )
{
	if (_actor == null)
	{
		return 1;
	}

	try
	{
		local r = _actor.getFlags().getAsInt(::Remilia.KindredRankFlag);
		return r <= 0 ? 1 : r;
	}
	catch (e)
	{
		return 1;
	}
};

::Remilia.setKindredRank <- function( _actor, _rank )
{
	if (_actor == null)
	{
		return;
	}

	try { _actor.getFlags().set(::Remilia.KindredRankFlag, _rank < 1 ? 1 : _rank); }
	catch (e) {}
};

// Flat bonus to every stat that the Kindred trait grants. Remilia herself is tuned as a Legends
// boss-grade protagonist; lesser Kindred fade by generation: rank 2 +15, rank 3 +10,
// rank 4 +5, rank 5+ +0.
::Remilia.getKindredStatBonus <- function( _actor )
{
	local rank = ::Remilia.getKindredRank(_actor);
	try
	{
		if (::Remilia.isRemiliaActor(_actor))
		{
			return ::Remilia.Config.FirstKindredStatBonusBase;
		}
	}
	catch (e) {}

	local steps = rank - 2;
	if (steps < 0) steps = 0;
	local bonus = ::Remilia.Config.KindredStatBonusBase - ::Remilia.Config.KindredStatBonusPerRank * steps;
	return bonus < 0 ? 0 : bonus;
};

::Remilia.getKindredMaxSired <- function( _sire )
{
	if (_sire == null)
	{
		return 0;
	}

	try
	{
		if (::Remilia.isRemiliaActor(_sire))
		{
			return ::Remilia.Config.FirstKindredMaxSired;
		}
	}
	catch (e) {}

	return ::Remilia.Config.KindredMaxSired;
};

// Trait icon for a given rank (Kindred1..Kindred10 art), clamped to what art exists.
::Remilia.KindredIconMax <- 10;
::Remilia.getKindredIcon <- function( _rank )
{
	local r = _rank;
	if (r < 1) r = 1;
	if (r > ::Remilia.KindredIconMax) r = ::Remilia.KindredIconMax;
	return "ui/traits/remilia_kindred" + r + ".png";
};

// "First generationKindred", "Second generationKindred", ... for display.
::Remilia.getKindredRankName <- function( _rank )
{
	local ordinals = ["first generation", "second generation", "three generations", "four generations", "Five generations", "six generations", "Seven generations", "Yashiro", "Nine generations", "Judai"];
	if (_rank >= 1 && _rank <= ordinals.len())
	{
		return ordinals[_rank - 1] + "Kindred";
	}
	return "Kindred(step position" + _rank + "）";
};

// ---------------------------------------------------------------------------
// Turning / siring & succession
// ---------------------------------------------------------------------------
// A Remilia can turn (sire) mortal companions into lesser Kindred. A sired Kindred's rank is
// the sire's rank + 1 (weaker: lower stat bonus, no ultimate). Each Kindred may keep a limited
// number of direct childer. A death during combat reserves that slot until battle end, so a
// mid-fight resurrection path cannot open duplicate direct descendants.

::Remilia.SireFlag <- "remilia.sire_id";   // entity id (as string) of who sired this Kindred
::Remilia.SiredSlotReservedFlag <- "remilia.sired_slot_reserved";

try
{
	if (!("SiredSlotReservations" in ::Remilia.Battle))
	{
		::Remilia.Battle.SiredSlotReservations <- {};
	}
}
catch (e) {}

// Is this actor a Remilia (a Kindred)? Marked by carrying the Remilia trait.
::Remilia.isKindred <- function( _actor )
{
	return ::Remilia.actorHasTrait(_actor, ::Remilia.Config.TraitID);
};

::Remilia.isBloodBagActor <- function( _actor )
{
	if (_actor == null) return false;

	try
	{
		return _actor.getSkills().hasSkill("effects.remilia_blood_bag");
	}
	catch (e) {}

	return false;
};

// All Kindred currently in the player roster. _requireAlive skips the fallen.
::Remilia.getAllPlayerKindred <- function( _requireAlive = true )
{
	local out = [];
	try
	{
		local roster = ::World.getPlayerRoster().getAll();
		foreach( bro in roster )
		{
			if (bro == null) continue;
			if (_requireAlive) { try { if (!bro.isAlive()) continue; } catch (e2) {} }
			if (::Remilia.isKindred(bro)) out.push(bro);
		}
	}
	catch (e) { ::Remilia.log("getAllPlayerKindred error: " + e); }
	return out;
};

::Remilia.isSiredSlotReserved <- function( _actor )
{
	if (_actor == null) return false;
	try { return _actor.getFlags().get(::Remilia.SiredSlotReservedFlag) == true; }
	catch (e) { return false; }
};

::Remilia.hasRecordedSire <- function( _actor )
{
	if (_actor == null) return false;
	try
	{
		local sireId = "" + _actor.getFlags().get(::Remilia.SireFlag);
		return sireId != "" && sireId != "false" && sireId != "null";
	}
	catch (e) {}

	return false;
};

::Remilia.markSiredSlotReserved <- function( _actor )
{
	if (_actor == null) return;
	if (!::Remilia.hasRecordedSire(_actor)) return;
	if (::Remilia.isSiredSlotReserved(_actor)) return;

	try
	{
		local sireId = "" + _actor.getFlags().get(::Remilia.SireFlag);
		_actor.getFlags().set(::Remilia.SiredSlotReservedFlag, true);

		if (!("SiredSlotReservations" in ::Remilia.Battle))
		{
			::Remilia.Battle.SiredSlotReservations <- {};
		}
		local current = 0;
		try
		{
			if (sireId in ::Remilia.Battle.SiredSlotReservations)
			{
				current = ::Remilia.Battle.SiredSlotReservations[sireId];
			}
		}
		catch (e2) {}
		::Remilia.Battle.SiredSlotReservations[sireId] <- current + 1;
	}
	catch (e) {}
};

::Remilia.clearSiredSlotReservation <- function( _actor )
{
	if (_actor == null) return;

	local wasReserved = ::Remilia.isSiredSlotReserved(_actor);

	try { _actor.getFlags().set(::Remilia.SiredSlotReservedFlag, false); }
	catch (e) {}

	local alive = true;
	try { alive = _actor.isAlive(); } catch (e) {}
	if (wasReserved || !alive)
	{
		try { _actor.getFlags().set(::Remilia.SireFlag, ""); } catch (e2) {}
	}
};

::Remilia.clearAllSiredSlotReservations <- function()
{
	try { ::Remilia.Battle.SiredSlotReservations <- {}; } catch (e0) {}

	try
	{
		foreach( bro in ::World.getPlayerRoster().getAll() )
		{
			if (bro != null) ::Remilia.clearSiredSlotReservation(bro);
		}
	}
	catch (e) {}

	try
	{
		foreach( instances in ::Tactical.Entities.getAllInstances() )
		{
			foreach( e in instances )
			{
				if (e != null) ::Remilia.clearSiredSlotReservation(e);
			}
		}
	}
	catch (e2) {}
};

::Remilia.getReservedSiredSlotCount <- function( _sire )
{
	if (_sire == null) return 0;

	try
	{
		local sireId = "" + _sire.getID();
		if (("SiredSlotReservations" in ::Remilia.Battle) && (sireId in ::Remilia.Battle.SiredSlotReservations))
		{
			return ::Remilia.Battle.SiredSlotReservations[sireId];
		}
	}
	catch (e) {}

	return 0;
};

// How many active Kindred name _sire as their sire. Dead childer only count while their battle
// reservation flag is still set.
::Remilia.countSiredBy <- function( _sire )
{
	if (_sire == null) return 0;
	local sireId = "" + _sire.getID();
	local n = 0;
	foreach( k in ::Remilia.getAllPlayerKindred(false) )
	{
		if (k.getID() == _sire.getID()) continue;
		// BB flags read back via get() (getAsString doesn't exist); unset returns false/null.
		try
		{
			if (("" + k.getFlags().get(::Remilia.SireFlag)) != sireId) continue;
			local alive = true;
			try { alive = k.isAlive(); } catch (e2) {}
			if (alive && !::Remilia.isSiredSlotReserved(k)) n++;
		}
		catch (e) {}
	}
	return n + ::Remilia.getReservedSiredSlotCount(_sire);
};

// Can _sire turn _target right now? Returns { ok = bool, reason = string }.
::Remilia.canSire <- function( _sire, _target )
{
	if (_sire == null || _target == null) return { ok = false, reason = "There is no goal." };
	if (!::Remilia.isKindred(_sire)) return { ok = false, reason = "Only Kindred can transform others." };
	if (_sire.getID() == _target.getID()) return { ok = false, reason = "Unable to transform oneself." };
	if (::Remilia.isKindred(_target)) return { ok = false, reason = "The target is already Kindred." };

	// 芙兰朵露带的是 trait.flandre，不是 trait.remilia，所以 isKindred 对她返回 false，
	// 之前会漏过这一关、让赐血可以选中她。她是初代真祖的妹妹，本来就不需要被谁转化。
	try
	{
		if (("Flandre" in ::getroottable()) && ::Flandre.isFlandreActor(_target))
		{
			return { ok = false, reason = "She was originally the blood of the Scarlet family." };
		}
	}
	catch (fe) {}

	try { if (!_target.isAlive()) return { ok = false, reason = "The dead cannot be transformed." }; } catch (e) {}
	if (::Remilia.countSiredBy(_sire) >= ::Remilia.getKindredMaxSired(_sire))
	{
		return { ok = false, reason = "This Kindred can no longer maintain more dependents." };
	}
	return { ok = true, reason = "" };
};

// Turn _target into a Kindred sired by _sire. Returns true on success.
::Remilia.turnIntoKindred <- function( _sire, _target )
{
	local check = ::Remilia.canSire(_sire, _target);
	if (!check.ok)
	{
		::Remilia.log("turnIntoKindred refused: " + check.reason);
		return false;
	}

	local newRank = ::Remilia.getKindredRank(_sire) + 1;
	if (!::Remilia.makeRemilia(_target, newRank)) return false;

	try { _target.getFlags().set(::Remilia.SireFlag, "" + _sire.getID()); } catch (e) {}

	local name = "?";
	try { name = _target.getName(); } catch (e) {}
	::Remilia.log("turned " + name + " into the " + ::Remilia.getKindredRankName(newRank));
	return true;
};

// Is there a living, higher-ranked Kindred WITHIN Config.FrenzySuppressRange tiles of _actor?
// (Lower rank number = higher rank.) Used by the frenzy: a nearby elder suppresses a starving
// Kindred's frenzy. Range 0 (or _actor not on the map) falls back to whole-field suppression.
::Remilia.hasHigherKindredOnField <- function( _actor )
{
	if (_actor == null) return false;
	local myRank = ::Remilia.getKindredRank(_actor);

	local range = 0;
	try { range = ::Remilia.Config.FrenzySuppressRange; } catch (e) {}
	local myTile = null;
	try { if (_actor.isPlacedOnMap()) myTile = _actor.getTile(); } catch (e) {}

	try
	{
		foreach( instances in ::Tactical.Entities.getAllInstances() )
		{
			foreach( e in instances )
			{
				if (e == null) continue;
				try
				{
					if (!e.isAlive() || !e.isPlacedOnMap()) continue;
					if (e.getID() == _actor.getID()) continue;
					if (!::Remilia.isKindred(e)) continue;
					if (::Remilia.getKindredRank(e) >= myRank) continue;

					// Range gate: only a nearby elder suppresses (unless range is off / no tile).
					if (range > 0 && myTile != null)
					{
						if (myTile.getDistanceTo(e.getTile()) > range) continue;
					}

					return true;
				}
				catch (inner) {}
			}
		}
	}
	catch (e) {}

	return false;
};

// When a Kindred dies, its childer are adopted by the dead one's own sire (the grandparent), so
// the lineage doesn't break: the surviving descendants stay tracked for hunger reduction and
// Responsibility. If the dead had no sire (the First Kindred), its childer become rootless.
::Remilia.reparentChilderOf <- function( _dead )
{
	if (_dead == null) return;

	try
	{
		local deadId = "" + _dead.getID();
		local deadSireId = "";
		try { deadSireId = "" + _dead.getFlags().get(::Remilia.SireFlag); } catch (e) {}
		if (deadSireId == "false" || deadSireId == "null") deadSireId = "";

		foreach( bro in ::World.getPlayerRoster().getAll() )
		{
			if (bro == null || !::Remilia.isKindred(bro)) continue;
			try
			{
				if (("" + bro.getFlags().get(::Remilia.SireFlag)) == deadId)
				{
					bro.getFlags().set(::Remilia.SireFlag, deadSireId);
				}
			}
			catch (e) {}
		}
	}
	catch (e) { ::Remilia.log("reparentChilderOf error: " + e); }
};

// Succession: when a Kindred dies, the next-lower living Kindred is promoted up one rank to fill
// the gap it leaves. Called from the death hook. Only one Kindred is promoted per death.
::Remilia.promoteOnKindredDeath <- function( _dead )
{
	if (_dead == null || !::Remilia.isKindred(_dead)) return;

	local deadRank = ::Remilia.getKindredRank(_dead);
	local best = null;
	local bestRank = 0;

	foreach( k in ::Remilia.getAllPlayerKindred(true) )
	{
		if (k.getID() == _dead.getID()) continue;
		local r = ::Remilia.getKindredRank(k);
		if (r > deadRank && (best == null || r < bestRank))
		{
			best = k;
			bestRank = r;
		}
	}

	if (best != null)
	{
		::Remilia.setKindredRank(best, bestRank - 1);
		try { best.getSkills().update(); } catch (e) {}   // refresh the rank stat bonus / trait icon

		local name = "?";
		try { name = best.getName(); } catch (e) {}
		::Remilia.log("succession: promoted " + name + " to the " + ::Remilia.getKindredRankName(bestRank - 1));
	}
};

