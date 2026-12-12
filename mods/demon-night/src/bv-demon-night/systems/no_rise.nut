// Brothers killed by demons must not rise as zombies. Vanilla human.nut schedules Tactical.Entities.resurrect for a
// resurrectable corpse (33% in an undead world, 2-3 rounds later). The demon hit hook records the name of each
// brother a demon hit (so deaths later from bleeding are covered too); the resurrect wrapper (installed at battle start) skips those corpses.
// Unverified in game: that the corpse object carries the same Name as the actor.
::BVDemonNight.NoRise <- { Names = {} };

::BVDemonNight.NoRiseMark <- function ( _victim, _attacker )
{
	// Install the resurrect guard lazily: Tactical.Entities.resurrect did not exist at battle start (install failed).
	if (!::BVDemonNight.NoRise.rawin("Installed")) ::BVDemonNight.NoRiseInstall();
	try
	{
		if (_attacker == null || _victim == null) return;
		if (_attacker.getFlags().get("BVDemon") != true) return;
		if (_victim.getFlags().get("BVDemon") == true) return;
		::BVDemonNight.NoRise.Names[_victim.getName()] <- true;
		::logInfo("[Demon Night][NoRise] marked " + _victim.getName() + " (hit by a demon)");
	}
	catch (e) { ::logInfo("[Demon Night][NoRise] mark skipped: " + e); }
};

::BVDemonNight.NoRiseInstall <- function ()
{
	try
	{
		if (!("Entities" in ::Tactical)) return;
		if (!("resurrect" in ::Tactical.Entities)) return;
		local orig = ::Tactical.Entities.resurrect;
		::BVDemonNight.NoRise.Installed <- true;
		::Tactical.Entities.resurrect = function ( _corpse )
		{
			try
			{
				local n = _corpse != null && ("Name" in _corpse) ? _corpse.Name : null;
				if (n != null && ::BVDemonNight.NoRise.Names.rawin(n))
				{
					::logInfo("[Demon Night][NoRise] blocked resurrection of " + n);
					return;
				}
			}
			catch (e) {}
			return orig(_corpse);
		};
	}
	catch (e) { ::logInfo("[Demon Night][NoRise] install failed: " + e); }
};
