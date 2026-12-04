// Tactical ambush: when a demon party is in battle, the rest of its squad is placed in a ring around
// the company's units (surround). Triggered once per battle from the player's onCombatStart.
::BVDemonNight.Ambush <- {
	Armed = false,

	Pending = 0,          // squad size of a demon party whose troops entered this battle
	PartyID = null,
	Faction = null,       // real tactical faction of the demon party's actors (taken from a placed actor)

	function reset() { this.Armed = false; this.Pending = 0; this.PartyID = null; },

	// Called for every troop placed in battle (tactical_entity_manager.setupEntity). A demon-party troop
	// marks the battle as a demon battle; the ambush itself waits for the company's onCombatStart.
	function onSetupEntity(_actor, _troop)
	{
		if (!("Party" in _troop) || _troop.Party == null || _troop.Party.isNull()) return;
		local party = _troop.Party;
		if (party.getFlags().get("BVDemonParty") != true) return;
		try { this.Faction = _actor.getFaction(); } catch (e) { ::BVDemonNight.warn("cannot read demon actor faction: " + e); }
		if (this.PartyID == party.getID()) return;
		this.PartyID = party.getID();
		this.Armed = false;
		this.Pending = party.getFlags().get("BVDemonSquad");
		::logInfo("[Demon Night][Ambush] demon party in battle id=" + this.PartyID + " squad=" + this.Pending);
	},

	function onPlayerCombatStart()
	{
		if (this.Armed || this.Pending <= 0) return;
		local c = ::BVDemonNight.Config;
		this.Armed = true;

		local need = this.Pending - c.DemonVanillaTroops;
		if (need <= 0) return;
		local players = [];
		try { players = ::Tactical.Entities.getInstancesOfFaction(::Const.Faction.Player); }
		catch (e) { ::BVDemonNight.warn("ambush: cannot list company units: " + e); return; }
		if (players.len() == 0) return;

		local script = ::Const.World.Spawn.Troops[c.DemonTroopPlaceholder].Script;
		local used = {}, placed = 0;
		for (local k = 0; k < need; k++)
		{
			local unit = players[k % players.len()];
			local tile = this.ringTile(unit.getTile(), used);
			if (tile == null) continue;
			used[tile.ID] <- true;
			local a = null;
			try { a = ::Tactical.spawnEntity(script, tile.Coords.X, tile.Coords.Y); }
			catch (e) { ::BVDemonNight.warn("ambush spawn failed: " + e); break; }
			if (a == null) continue;
			// Same faction as the demon party's actors (Battle Valkyries uses the boss's getFaction() for its guards).
			local f = this.Faction != null ? this.Faction : ::Const.Faction.Undead;
			try { a.setFaction(f); }
			catch (e) { ::BVDemonNight.warn("ambush setFaction failed: " + e); }
			placed++;
		}
		::logInfo("[Demon Night][Ambush] placed=" + placed + " of need=" + need + " around company units=" + players.len());
	},

	// BFS from one company unit, distance AmbushRing[0]..[1], free and on the same level.
	function ringTile( _origin, _used )
	{
		local r = ::BVDemonNight.Config.AmbushRing;
		local queue = [_origin], seen = {};
		seen[_origin.ID] <- true;
		for (local i = 0; i < queue.len() && i < 150; ++i)
		{
			local tile = queue[i], d = _origin.getDistanceTo(tile);
			if (d >= r[0] && d <= r[1] && tile.IsEmpty && !(tile.ID in _used) && tile.IsVisibleForEntity
				&& ::Math.abs(_origin.Level - tile.Level) <= 1) return tile;
			if (d < r[1]) for (local dir = 0; dir < 6; ++dir)
			{
				if (!tile.hasNextTile(dir)) continue;
				local next = tile.getNextTile(dir);
				if (!(next.ID in seen)) { seen[next.ID] <- true; queue.push(next); }
			}
		}
		return null;
	}
};
