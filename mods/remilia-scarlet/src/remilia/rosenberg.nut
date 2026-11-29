// The Rosenberg Clan Ruin Castle: a one-per-campaign, revealed location that awards Finsterfang of
// Rosenberg when cleared. Reuses the Hunter Lodge helpers (findLandTileNear, revealLodge). Placed
// once for a Kindred coven; clearing it drops the sword as loot (via a flag-gated onDropLootForPlayer
// hook) and sets a done flag so it never returns. Driven once/day from the Kindred trait's onNewDay.

::Remilia.RosenbergCastleFlag <- "remilia.rosenberg_castle_id";  // entity id (on ::World.Flags)
::Remilia.RosenbergDoneFlag <- "remilia.rosenberg_done";         // 1 once cleared
::Remilia.RosenbergTickDayFlag <- "remilia.rosenberg_tick_day";  // once-a-day guard
::Remilia.RosenbergInstanceFlag <- "remilia.rosenberg_castle";   // marker set ON the location

// Place the castle at range from the player, garrisoned by an elite order, revealed and attackable.
::Remilia.spawnRosenbergCastle <- function( _player )
{
	local c = ::Remilia.Config;
	local tile = ::Remilia.findLandTileNear(_player.getTile(), c.RosenbergDistanceMin, c.RosenbergDistanceMax);
	if (tile == null) { ::Remilia.log("rosenberg: no valid tile found"); return null; }

	local loc = null;
	try
	{
		loc = ::World.spawnLocation(c.RosenbergScript, tile.Coords);
		if (loc == null) { ::Remilia.log("rosenberg: spawnLocation returned null"); return null; }
		try { loc.m.Name = c.RosenbergName; } catch (e) {}
		try { loc.m.IsAttackable = true; } catch (e) {}
		try { loc.getFlags().set(::Remilia.RosenbergInstanceFlag, true); } catch (e) {}   // so the loot hook knows this one
		try
		{
			local fac = ::World.FactionManager.getFactionOfType(::Const.FactionType[c.RosenbergFaction]);
			fac.addSettlement(loc, false);
		}
		catch (e) { ::Remilia.log("rosenberg faction error: " + e); }
		try
		{
			if (c.RosenbergDefenders in ::Const.World.Spawn)
				loc.setDefenderSpawnList(::Const.World.Spawn[c.RosenbergDefenders]);
		}
		catch (e) { ::Remilia.log("rosenberg defenders error: " + e); }
		try { loc.m.Resources = c.RosenbergResources; } catch (e) {}

		::Remilia.revealLodge(loc);
		::Remilia.log("Rosenberg Clan Ruin Castle raised at " + tile.SquareCoords.X + "," + tile.SquareCoords.Y);
	}
	catch (e)
	{
		::Remilia.log("rosenberg spawn error: " + e);
		return null;
	}
	return loc;
};

// Once-a-day driver (self-guards). Raises the castle once for a Kindred coven, keeps it revealed,
// and marks the quest done once the player clears it (the sword itself drops via the loot hook).
::Remilia.tickRosenbergCastle <- function()
{
	if (!::Remilia.Config.RosenbergEnabled) return;

	local player = null;
	try { player = ::World.State.getPlayer(); } catch (e) { return; }
	if (player == null) return;

	local lf = ::World.Flags;
	local day = 0;
	try { day = ::World.getTime().Days; } catch (e) { return; }
	if (day <= 0) return;
	if (lf.getAsInt(::Remilia.RosenbergTickDayFlag) == day) return;
	lf.set(::Remilia.RosenbergTickDayFlag, day);

	if (lf.getAsInt(::Remilia.RosenbergDoneFlag) == 1) return;   // already cleared

	local coven = ::Remilia.getCovenInfo();
	if (coven.count == 0) return;   // Kindred only

	local castleId = lf.getAsInt(::Remilia.RosenbergCastleFlag);
	if (castleId != 0)
	{
		local castle = null;
		try { castle = ::World.getEntityByID(castleId); } catch (e) { castle = null; }
		local alive = false;
		try { alive = (castle != null && !castle.isNull() && castle.isAttackable()); }
		catch (e) { alive = (castle != null); }

		if (alive)
		{
			::Remilia.revealLodge(castle);   // keep it visible
			return;
		}
		// The castle stood and is now gone -> the player cleared it. Finsterfang already dropped as
		// loot via the hook; just close the quest so it never respawns.
		lf.set(::Remilia.RosenbergDoneFlag, 1);
		::Remilia.log("Rosenberg Clan Ruin Castle cleared - the quest is complete.");
		return;
	}

	// Never raised yet -> raise it once.
	local castle = ::Remilia.spawnRosenbergCastle(player);
	if (castle != null) lf.set(::Remilia.RosenbergCastleFlag, castle.getID());
};

// Drop Finsterfang as loot when the Rosenberg castle is cleared. The castle is a re-themed bandit
// camp, so we hook that location's loot and gate on the instance flag - normal bandit camps and the
// Hunter Lodge (also bandit camps) are untouched.
try
{
	::Remilia.MH.hook("scripts/entity/world/locations/bandit_camp_location", function(q) {
		q.onDropLootForPlayer = @(__original) function( _lootTable )
		{
			__original(_lootTable);
			try
			{
				if (("" + this.getFlags().get(::Remilia.RosenbergInstanceFlag)) == "true")
				{
					_lootTable.push(::new("scripts/items/weapons/remilia_finsterfang"));
					::Remilia.log("Rosenberg Castle loot: Finsterfang dropped");
				}
			}
			catch (e) { ::Remilia.log("rosenberg loot error: " + e); }
		}
	});
}
catch (e) { ::Remilia.log("rosenberg loot hook error: " + e); }

