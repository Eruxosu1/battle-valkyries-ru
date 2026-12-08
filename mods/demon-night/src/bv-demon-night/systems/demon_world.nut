// Stage 2b: world-map attack. One hostile demon party is spawned on the world map and pursues the company
// with an intercept order (same mechanism as the Battle Valkyries disaster wheel). Contact starts the battle.
// Ambush placement on the tactical map is a separate step (not in this file).
// Patterns copied from battle-valkyries/systems/disaster_wheel.nut and systems/enemy_expansion.nut.
::BVDemonNight.Demon <- {

	// IDs of parties spawned by this mod in the current session (not saved; cleaned at dawn).
	// IDs, not object references: after a battle the engine frees the destroyed party, and touching a freed
	// native object is a critical exception that try/catch cannot stop (crash after the first campaign battle).
	Active = [],
	Ticks = 0,

	// Dawn: attackers that did not reach the company disappear. Parties in battle are left alone.
	function dawnCleanup()
	{
		local removed = 0, kept = 0;
		foreach (id in this.Active)
		{
			local p = this.resolve(id);
			if (p == null) continue;
			local inBattle = false;
			try { inBattle = (p.isInCombat != null && p.isInCombat()); } catch (e) { inBattle = false; }
			if (inBattle) { kept++; continue; }
			try { p.die(); removed++; } catch (e) { ::BVDemonNight.warn("dawn cleanup failed: " + e); }
		}
		this.Active = [];
		::logInfo("[Demon Night][Dawn] removed=" + removed + " kept_in_battle=" + kept);
	}

	// Party by ID, or null when it no longer exists (destroyed in battle, removed, battle running).
	function resolve( _id )
	{
		local p = null;
		try { p = ::World.getEntityByID(_id); } catch (e) { p = null; }
		if (p == null || ::isNull(p)) return null;
		return p;
	}

	// Periodic chase diagnostic: distance between the company and each attacking party.
	function chaseLog()
	{
		this.Ticks++;
		if (this.Ticks % 10 != 0 || this.Active.len() == 0) return;
		local pp = ::World.State.getPlayer().getTile().Coords;
		local alive = [];
		foreach (id in this.Active)
		{
			local p = this.resolve(id);
			if (p == null) continue;
			alive.push(id);
			try
			{
				local q = p.getTile().Coords;
				local d = ::Math.max(::Math.abs(q.X - pp.X), ::Math.abs(q.Y - pp.Y));
				::logInfo("[Demon Night][Chase] party=" + p.getID() + " tile " + q.X + "," + q.Y + " company tile " + pp.X + "," + pp.Y + " dist=" + d + " orders=" + p.getController().getOrders().len());
			}
			catch (e) { ::logInfo("[Demon Night][Chase] read failed: " + e); }
		}
		this.Active = alive;
	}

	// Tile ring around the company, BFS from the company tile (same rules as the disaster wheel).
	function spawnTile( _reserved )
	{
		local c = ::BVDemonNight.Config;
		local origin = ::World.State.getPlayer().getTile();
		local nav = ::World.getNavigator();
		local settings = nav.createSettings();
		settings.ActionPointCosts = ::Const.World.TerrainTypeNavCost_Flat;
		local queue = [origin], seen = {}, occupied = clone _reserved, shift = ::Math.rand(0, 5);
		seen[origin.ID] <- true;
		foreach (entity in ::World.getAllEntitiesVisibleAtPos(::World.State.getPlayer().getPos(), 1000.0))
			if (entity != null && entity.isAlive()) occupied[entity.getTile().ID] <- true;
		for (local i = 0; i < queue.len() && i < 300; ++i)
		{
			local tile = queue[i], distance = origin.getDistanceTo(tile);
			if (distance >= c.DemonWorldRing[0] && distance <= c.DemonWorldRing[1] && !tile.IsOccupied && !(tile.ID in occupied)
				&& tile.Type != ::Const.World.TerrainType.Ocean && tile.Type != ::Const.World.TerrainType.Shore
				&& !nav.findPath(origin, tile, settings, 0).isEmpty()) return tile;
			if (distance < c.DemonWorldRing[1]) for (local step = 0; step < 6; ++step)
			{
				local direction = (step + shift) % 6;
				if (!tile.hasNextTile(direction)) continue;
				local next = tile.getNextTile(direction);
				if (!(next.ID in seen)) { seen[next.ID] <- true; queue.push(next); }
			}
		}
		return null;
	}

	// Numeric entity type for the troop (mod_legends does ++entityTypes[t.ID]). Reuses an existing
	// enemy type so no new entity type is needed; falls back to the last index of the enum.
	function entityTypeId()
	{
		local et = ::Const.EntityType;
		foreach (name in [ "ZombieKnight", "Zombie", "BanditThug" ])
		{
			if (name in et) return et[name];
		}
		return et.len() - 1;
	}

	// Troop template for the world party: a demon tactical entity instead of a bandit.
	function ensureTroopTemplate()
	{
		local c = ::BVDemonNight.Config;
		if (c.DemonTroopPlaceholder in ::Const.World.Spawn.Troops) return;
		// Start from a complete vanilla troop (it carries every field the world code reads, e.g. Row when
		// the party is serialized) and override only what is demon-specific.
		local troop = clone ::Const.World.Spawn.Troops.BanditThug;
		// Squirrel: plain assignment to a key the table does not have raises "the index ... does not exist".
		// rawset creates the key when it is missing and overwrites it when it exists.
		troop.rawset("ID", this.entityTypeId());   // mod_legends uses troop.ID as an index into an array sized Const.EntityType.len()
		troop.rawset("Script", c.DemonTacticalScript);
		troop.rawset("Strength", 60);
		troop.rawset("Cost", 0);
		troop.rawset("Variant", 0);
		troop.rawset("Name", "Демон");
		::Const.World.Spawn.Troops[c.DemonTroopPlaceholder] <- troop;
		::logInfo("[Demon Night][Troop] registered " + c.DemonTroopPlaceholder + " -> " + c.DemonTacticalScript);
	},

	// Spawns one attack party with `_squad` troops and sends it after the company.
	// Returns the party, or null. Troops are PLACEHOLDERS (vanilla BanditThug) until demon troop scripts exist.
	function spawnAttack( _squad, _day )
	{
		local c = ::BVDemonNight.Config;
		local tile = this.spawnTile({});
		if (tile == null) { ::BVDemonNight.warn("no free tile in ring " + c.DemonWorldRing[0] + "-" + c.DemonWorldRing[1] + "; no attack"); return null; }

		local faction = ::World.FactionManager.getFactionOfType(::Const.FactionType[c.DemonFaction]);
		local party = null;
		try
		{
			party = ::World.spawnEntity(c.DemonPartyScript, tile.Coords.X, tile.Coords.Y);
			party.setFaction(faction.getID());
			party.setName("Демоны");
			party.setDescription("Ночная атака демонов. Гонятся за отрядом.");
			party.getFlags().set("BVDemonParty", true);
			party.getFlags().set("BVDemonDay", _day);

			party.getFlags().set("BVDemonSquad", _squad);
			local vanilla = _squad < c.DemonVanillaTroops ? _squad : c.DemonVanillaTroops;
			this.ensureTroopTemplate();
			for (local i = 0; i < vanilla; i++)
			{
				if (!(c.DemonTroopPlaceholder in ::Const.World.Spawn.Troops)) throw "placeholder troop template missing";
				local troop = clone ::Const.World.Spawn.Troops[c.DemonTroopPlaceholder];
				troop.Variant = 0;
				::Const.World.Common.addTroop(party, { Type = troop }, false, 0);
			}
			party.updateStrength();
			party.setVisibleInFogOfWar(true);
			this.Active.push(party.getID());

			// Speed: same API Aura Power uses (party.setMovementSpeed on the base world speed).
			try { party.setMovementSpeed(::Const.World.MovementSettings.Speed * c.DemonSpeedMult); }
			catch (e) { ::BVDemonNight.warn("setMovementSpeed failed (" + e + "); demons move at normal speed"); }

			// Pursuit: intercept the company (same calls as the disaster wheel).
			local order = ::new("scripts/ai/world/orders/intercept_order");
			order.setTarget(::World.State.getPlayer());
			party.getController().clearOrders();
			party.getController().addOrder(order);

			local pt = ::World.State.getPlayer().getTile().Coords;
			local dist = ::Math.max(::Math.abs(tile.Coords.X - pt.X), ::Math.abs(tile.Coords.Y - pt.Y));
			::logInfo("[Demon Night][Attack] party spawned at tile " + tile.Coords.X + "," + tile.Coords.Y + " company at tile " + pt.X + "," + pt.Y + " dist=" + dist + " squad=" + _squad + " faction=" + c.DemonFaction + " day=" + _day);
			return party;
		}
		catch (e)
		{
			if (party != null) party.die();
			::logError("[Demon Night] attack party failed: " + e);
			return null;
		}
	}
};
