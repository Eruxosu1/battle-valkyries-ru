// Stage 3 (part 1): knockback from a ranged demon hit (design: TACTICS.md section 9).
// A hit from 2+ tiles pushes the struck company unit one tile away from the shooter. If the tile
// behind it holds another company unit, that unit is pushed too (the line breaks as a chain).
// The push direction is the shooter's direction, so the company can tell where the shot came from.
// Calls used here were confirmed by the API probe: setTile (unit), hasNextTile/getNextTile/
// getDirectionTo/getDistanceTo/IsEmpty (tile). getEntity on a tile is NOT confirmed: see the log.
::BVDemonNight.Knockback <- {

	MinRange = 2,

	function isDemon( _actor )
	{
		try { return _actor.getFlags().get("BVDemon") == true; } catch (e) { return false; }
	},

	// Called from the actor damage hook when a demon hits a company unit.
	function onHit( _target, _shooter )
	{
		if (_target == null || _shooter == null) return;
		if (!this.isDemon(_shooter)) return;
		try { if (!_target.isAlliedWithPlayer()) return; } catch (e) { return; }
		// A brother killed by this very hit has no tile any more: getTile() returns null, and calling a method on it
		// raised a critical exception. Check both ends before any geometry.
		if (!_target.isAlive() || !_shooter.isAlive()) return;
		local tShooter = _shooter.getTile(), tTarget = _target.getTile();
		if (tShooter == null || tTarget == null) return;
		local dist = tShooter.getDistanceTo(tTarget);
		if (dist < this.MinRange) return;
		local dir = tShooter.getDirectionTo(tTarget);
		::logInfo("[Demon Night][Shot] target=" + _target.getName() + " dist=" + dist + " dir=" + dir + " from tile " + tShooter.Coords.X + "," + tShooter.Coords.Y);
		this.push(_target, dir);
	},

	// Moves the chain of company units one tile in `_dir`. Stops at the first free tile or 3 units.
	function push( _target, _dir )
	{
		local chain = [ _target ];
		local cur = _target.getTile();
		local dest = null;
		for (local i = 0; i < 3; i++)
		{
			if (!cur.hasNextTile(_dir)) break;
			local nxt = cur.getNextTile(_dir);
			if (nxt.IsEmpty) { dest = nxt; break; }
			local occupant = null;
			try { occupant = nxt.getEntity(); } catch (e) { occupant = null; }
			if (occupant == null)
			{
				::logInfo("[Demon Night][Shot] blocked: tile occupied, occupant unknown (tile.getEntity not available) - no push");
				return;
			}
			chain.push(occupant);
			cur = nxt;
		}
		if (dest == null)
		{
			::logInfo("[Demon Night][Shot] no free tile behind the line - no push");
			return;
		}
		// Move from the front of the line backwards, so each unit steps into the tile its neighbour left.
		local tiles = [ _target.getTile() ];
		local t = _target.getTile();
		for (local i = 1; i < chain.len(); i++) { t = t.getNextTile(_dir); tiles.push(t); }
		tiles.push(dest);
		for (local i = chain.len() - 1; i >= 0; i--)
		{
			try { chain[i].setTile(tiles[i + 1]); }
			catch (e) { ::logInfo("[Demon Night][Shot] setTile failed: " + e); return; }
		}
		::logInfo("[Demon Night][Shot] pushed " + chain.len() + " unit(s) one tile in dir " + _dir);
	}
};
