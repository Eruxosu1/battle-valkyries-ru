// Brothers killed by demons must not rise as zombies. Vanilla human.nut schedules Tactical.Entities.resurrect for a
// resurrectable corpse (33% in an undead world, 2-3 rounds later). The demon hit hook records the name of each
// brother a demon hit (so deaths later from bleeding are covered too); the resurrect wrapper (installed at battle start) skips those corpses.
// Unverified in game: that the corpse object carries the same Name as the actor.
::BVDemonNight.NoRise <- { Names = {}, Tiles = {} };

::BVDemonNight.NoRiseMark <- function ( _victim, _attacker )
{
	// Install the resurrect guard lazily: Tactical.Entities.resurrect did not exist at battle start (install failed).
	if (!::BVDemonNight.NoRise.rawin("Installed")) ::BVDemonNight.NoRiseInstall();
	try
	{
		if (_attacker == null || _victim == null) return;
		if (_attacker.getFlags().get("BVDemon") != true) return;
		if (_victim.getFlags().get("BVDemon") == true) return;
		local n = _victim.getName();
		::BVDemonNight.NoRise.Names[n] <- true;
		// Remember the tile while the brother is alive, so his corpse can be found after death.
		if (_victim.isAlive() && _victim.getTile() != null) ::BVDemonNight.NoRise.Tiles[n] <- _victim.getTile();
		// Undead raise corpses directly (ai_raise_undead.nut reads Properties.get("Corpse").IsResurrectable),
		// so the flag on the corpse is what stops it. Set it as soon as the brother is dead.
		if (!_victim.isAlive() && ::BVDemonNight.NoRise.Tiles.rawin(n))
		{
			local t = ::BVDemonNight.NoRise.Tiles[n];
			if (t != null && t.Properties.has("Corpse"))
			{
				t.Properties.get("Corpse").IsResurrectable = false;
				::logInfo("[Demon Night][NoRise] corpse of " + n + " set not resurrectable");
			}
		}
		::logInfo("[Demon Night][NoRise] marked " + n + " (hit by a demon)");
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

// Sweep: at the start of every demon turn, flag as not resurrectable the corpse of every brother a demon has hit
// (their tiles were recorded while alive). Covers corpses that appeared after the hit hook returned, such as a
// brother who died from bleeding or whose corpse was created a moment later.
::BVDemonNight.NoRiseSweep <- function ()
{
	try
	{
		foreach (n, t in ::BVDemonNight.NoRise.Tiles)
		{
			if (t == null || !t.Properties.has("Corpse")) continue;
			local c = t.Properties.get("Corpse");
			if (c.IsResurrectable)
			{
				c.IsResurrectable = false;
				::logInfo("[Demon Night][NoRise] sweep: corpse of " + n + " set not resurrectable");
			}
		}
	}
	catch (e) { ::logInfo("[Demon Night][NoRise] sweep skipped: " + e); }
};
