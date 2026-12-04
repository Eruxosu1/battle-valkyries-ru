// Spawn probe (one-shot per session). Engine instances cannot be enumerated (foreach fails with _nexti),
// so this checks CANDIDATE member names with obj[name] != null, the same way the world probe does.
// The log lists which names exist; the spawn code will use only names that show up as present.
::BVDemonNight.SpawnProbe <- {
	Done = false,

	function check( _label, _obj, _names )
	{
		if (_obj == null) { ::logInfo("[Demon Night][SpawnProbe] " + _label + ": object is null"); return; }
		local present = [];
		local missing = [];
		foreach (n in _names)
		{
			local ok = false;
			try { ok = (_obj[n] != null); } catch (e) { ok = false; }
			if (ok) present.push(n); else missing.push(n);
		}
		::logInfo("[Demon Night][SpawnProbe] " + _label + " present: " + ::BVDemonNight.Plan.join(present) + " | MISSING: " + ::BVDemonNight.Plan.join(missing));
	},

	function run()
	{
		if (this.Done) return;
		this.Done = true;
		local spawnNames = [ "spawnEntity", "spawnEnemy", "spawnParty", "spawn", "createEntity", "getAllEntitiesAtPos", "getEntities", "getAllEntities", "getEnemies", "getEntityByID", "getEntityByID", "getAllEntitiesInTile", "getNumberOfAllies", "getNumberOfEnemies", "isVisibleToEnemy", "getTile", "getTileSquare", "getNextTile", "getTileByCoordinates", "isTileVisible", "getVisibilityMap" ];
		try { this.check("Tactical", ::Tactical, spawnNames); } catch (e) { ::logInfo("[Demon Night][SpawnProbe] Tactical: " + e); }
		try { this.check("Tactical.Entities", ::Tactical.Entities, spawnNames); } catch (e) { ::logInfo("[Demon Night][SpawnProbe] Tactical.Entities: " + e); }
		try { this.check("World.EntityManager", ::World.EntityManager, spawnNames); } catch (e) { ::logInfo("[Demon Night][SpawnProbe] World.EntityManager: " + e); }
		try { this.check("World.State", ::World.State, spawnNames); } catch (e) { ::logInfo("[Demon Night][SpawnProbe] World.State: " + e); }
		try { this.check("World.FactionManager", ::World.FactionManager, [ "getFactionOfType", "getFaction", "createFaction", "getAllFactions" ]); } catch (e) {}
		try
		{
			local p = ::World.State.getPlayer();
			if (p != null)
			{
				local t = p.getTile();
				this.check("player.tile", t, [ "X", "Y", "Coords", "SquareCoords", "Pos", "Position", "Level", "IsOccupied", "IsEmpty", "getX", "getY" ]);
			}
		}
		catch (e) { ::logInfo("[Demon Night][SpawnProbe] tile: " + e); }
	}
};
