// Tactical ambush: when a demon party is in battle, the company is plunged into darkness (vision cap) and the
// rest of the demon squad is placed HIDDEN around the company as a whole (compass sectors), not in a line.
// Triggered once per battle from the player's onCombatStart. Design: docs/TACTICS.md.
::BVDemonNight.Ambush <- {
	Armed = false,

	Pending = 0,          // squad size of a demon party whose troops entered this battle
	PartyID = null,
	Faction = null,       // real tactical faction of the demon party's actors (taken from a placed actor)

	CurrentVision = null,   // vision cap of the current demon battle (rolled in onPlayerCombatStart)

	function reset() { this.Armed = false; this.Pending = 0; this.PartyID = null; this.CurrentVision = null; },

	// 75% of demon battles: BattleVision (4). 25%: BattleVisionShort (3). Rolled once per battle.
	// One-shot probe for the knockback stage: which move/position calls exist on a company unit and its tile.
	KnockbackProbed = false,
	function probeKnockback( _unit )
	{
		if (this.KnockbackProbed || _unit == null) return;
		this.KnockbackProbed = true;
		local names = [ "setTile", "moveTo", "setPos", "getPos", "getTile", "setDirection", "getDirection", "getFaction", "isAlive", "isPlayerControlled" ];
		local present = [], missing = [];
		foreach (n in names) { local ok = false; try { ok = (_unit[n] != null); } catch (e) {} if (ok) present.push(n); else missing.push(n); }
		local tnames = [ "hasNextTile", "getNextTile", "getDistanceTo", "getDirectionTo", "IsEmpty", "IsOccupied", "Coords", "Level", "Type" ];
		local tpresent = [], tmissing = [];
		local t = _unit.getTile();
		foreach (n in tnames) { local ok = false; try { ok = (t[n] != null); } catch (e) {} if (ok) tpresent.push(n); else tmissing.push(n); }
		::logInfo("[Demon Night][Knockback] unit present: " + ::BVDemonNight.Plan.join(present) + " | MISSING: " + ::BVDemonNight.Plan.join(missing));
		::logInfo("[Demon Night][Knockback] tile present: " + ::BVDemonNight.Plan.join(tpresent) + " | MISSING: " + ::BVDemonNight.Plan.join(tmissing));
	},

	function rollVision()
	{
		local c = ::BVDemonNight.Config;
		this.CurrentVision = (::Math.rand(1, 100) <= c.BattleVisionShortChance) ? c.BattleVisionShort : c.BattleVision;
		::logInfo("[Demon Night][Vision] roll cap=" + this.CurrentVision + " (short chance " + c.BattleVisionShortChance + "%)");
	},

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

	// The squad follows the brothers the player actually fielded (the roster on the field at combat start), not the
	// whole company: the count is taken here, from the player units on the tactical map.
	function recountFromDeployed()
	{
		try
		{
			local valk = 0, others = 0;
			foreach (a in ::Tactical.Entities.getInstancesOfFaction(::Const.Faction.Player))
			{
				if (!a.isAlive()) continue;
				if (::BVDemonNight.Balance.isValkyrie(a)) valk++; else others++;
			}
			if (valk + others > 0)
			{
				this.Pending = ::BVDemonNight.Plan.demonCount(valk, others, false);
				::logInfo("[Demon Night][Ambush] deployed valkyries=" + valk + " others=" + others + " -> squad=" + this.Pending);
			}
		}
		catch (e) { ::logInfo("[Demon Night][Ambush] recount skipped: " + e); }
	},

	function onPlayerCombatStart()
	{
		if (!this.Armed) this.recountFromDeployed();
		if (this.Armed || this.Pending <= 0) return;
		local c = ::BVDemonNight.Config;
		this.Armed = true;

		local players = [];
		try { players = ::Tactical.Entities.getInstancesOfFaction(::Const.Faction.Player); }
		catch (e) { ::BVDemonNight.warn("ambush: cannot list company units: " + e); return; }
		if (players.len() == 0) return;

		// 1) Darkness first: company vision is capped, so the ring below really is out of sight.
		this.rollVision();
		if (players.len() > 0) this.probeKnockback(players[0]);
		if (players.len() > 0) ::BVDemonNight.MovementProbe.run(players[0]);
		this.applyDarkness(players);

		// 2) Ambush ring.
		local need = this.Pending - c.DemonVanillaTroops;
		if (need <= 0) return;
		local tiles = this.hiddenTiles(players, need);
		local script = c.DemonTacticalScript;
		local placed = 0;
		foreach (tile in tiles)
		{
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
		::logInfo("[Demon Night][Ambush] placed=" + placed + " of need=" + need + " hidden tiles=" + tiles.len() + " company units=" + players.len());
	},

	// Adds the hidden vision-cap effect to every company unit and logs the resulting vision.
	function applyDarkness( _players )
	{
		local ok = 0, vision = -1;
		foreach (u in _players)
		{
			try
			{
				if (!u.getSkills().hasSkill("effects.bv_dn_darkness"))
					u.getSkills().add(::new("scripts/skills/effects/bv_dn_darkness_effect"));
				try { u.updateVisibilityForFaction(); } catch (e2) {}
				try { vision = u.getCurrentProperties().Vision; } catch (e3) {}
				ok++;
			}
			catch (e) { ::BVDemonNight.warn("darkness failed on a unit: " + e); }
		}
		::logInfo("[Demon Night][Darkness] cap=" + this.CurrentVision + " applied=" + ok + " of " + _players.len() + " last unit vision=" + vision);
	},

	// Free tiles that no company unit can see (distance to the NEAREST unit in AmbushHideDist), spread over compass
	// sectors around the company centre so that demons come from all sides. Returns up to _need tiles.
	function hiddenTiles( _players, _need )
	{
		local c = ::BVDemonNight.Config;
		local lo = c.AmbushHideDist[0], hi = c.AmbushHideDist[1], sectors = c.AmbushSectors;

		// Company centre in "flat" coordinates (hex offset coords -> approximate plane).
		local cx = 0.0, cy = 0.0;
		foreach (u in _players) { local f = this.flat(u.getTile()); cx += f.x; cy += f.y; }
		cx /= _players.len(); cy /= _players.len();

		// Candidates: BFS from every company unit out to `hi`, deduplicated.
		local seen = {}, buckets = [];
		for (local s = 0; s < sectors; s++) buckets.push([]);
		foreach (u in _players)
		{
			local origin = u.getTile();
			local queue = [origin], local_seen = {};
			local_seen[origin.ID] <- true;
			for (local i = 0; i < queue.len() && i < 400; ++i)
			{
				local tile = queue[i], d = origin.getDistanceTo(tile);
				if (d >= lo && !(tile.ID in seen))
				{
					seen[tile.ID] <- true;
					if (tile.IsEmpty && this.nearestDist(tile, _players) >= lo && this.nearestDist(tile, _players) <= hi
						&& ::Math.abs(origin.Level - tile.Level) <= 1)
						buckets[this.sector(tile, cx, cy, sectors)].push(tile);
				}
				if (d < hi) for (local dir = 0; dir < 6; ++dir)
				{
					if (!tile.hasNextTile(dir)) continue;
					local next = tile.getNextTile(dir);
					if (!(next.ID in local_seen)) { local_seen[next.ID] <- true; queue.push(next); }
				}
			}
		}

		// Round-robin over sectors, random tile in each, so every side gets demons.
		local result = [], start = ::Math.rand(0, sectors - 1);
		local guard = 0;
		while (result.len() < _need && guard++ < _need * sectors + 10)
		{
			local any = false;
			for (local k = 0; k < sectors && result.len() < _need; k++)
			{
				local b = buckets[(start + k) % sectors];
				if (b.len() == 0) continue;
				local idx = ::Math.rand(0, b.len() - 1);
				result.push(b[idx]);
				b.remove(idx);
				any = true;
			}
			if (!any) break;
		}
		return result;
	},

	function nearestDist( _tile, _players )
	{
		local best = 9999;
		foreach (u in _players) { local d = u.getTile().getDistanceTo(_tile); if (d < best) best = d; }
		return best;
	},

	// Hex offset coords -> flat plane (approximate, only used to pick a compass sector).
	function flat( _tile )
	{
		local x = _tile.Coords.X, y = _tile.Coords.Y;
		return { x = x * 1.5, y = y * 1.732 + (x % 2) * 0.866 };
	},

	// Compass sector without trigonometry: quadrant x (|dx| > |dy|), only valid for 8 sectors; other counts fall back to 4.
	function sector( _tile, _cx, _cy, _sectors )
	{
		local f = this.flat(_tile), dx = f.x - _cx, dy = f.y - _cy;
		local quadrant = dx >= 0 ? (dy >= 0 ? 0 : 3) : (dy >= 0 ? 1 : 2);
		if (_sectors < 8) return quadrant % _sectors;
		local adx = dx < 0 ? -dx : dx, ady = dy < 0 ? -dy : dy;
		return (quadrant * 2 + (adx > ady ? 0 : 1)) % _sectors;
	}
};
