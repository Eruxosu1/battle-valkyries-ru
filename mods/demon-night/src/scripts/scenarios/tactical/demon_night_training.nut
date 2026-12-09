// Demon Night: training battle (tactical scenario). Test ground for demon units and skills.
// A small company of plain units against a row of demon units (scripts/entity/tactical/enemies/demon_night/*).
// Built on the same template as the Legends demon scenarios. Launched from the "Выбор сценария" menu (id 50).
this.demon_night_training <- this.inherit("scripts/scenarios/tactical/scenario_template", {
	m = {},

	function generate()
	{
		this.logDebug("DemonNightTraining::generate()");
		this.createStash();
		this.initMap();
		this.initEntities();
		this.initStash();
		this.Tactical.Entities.makeEnemiesKnownToAI();
		this.Tactical.getCamera().Level = 1;
		::BVDemonNight.MovementRecon.runTraining();
	}

	function initMap()
	{
		local map = this.MapGen.get("tactical.hills_steppe");
		local minX = map.getMinX();
		local minY = map.getMinY();
		this.Tactical.resizeScene(minX, minY);
		map.fill({ X = 0, Y = 0, W = minX, H = minY }, null);
	}

	function initEntities()
	{
		local entity;
		local items;

		for (local x = 10; x < 20; x = ++x)
		{
			for (local y = 10; y < 20; y = ++y)
			{
				this.Tactical.getTile(x, y).removeObject();
			}
		}

		// Company: plain units with simple gear (no named items, so the battle is about the enemies).
		local company = [
			[ 12, 12, 15, 15, "scripts/items/armor/padded_leather", "scripts/items/weapons/billhook" ],
			[ 12, 12, 13, 13, "scripts/items/armor/leather_tunic", "scripts/items/weapons/billhook" ],
			[ 11, 11, 14, 14, "scripts/items/armor/thick_tunic", "scripts/items/weapons/hunting_bow" ],
			[ 13, 13, 11, 11, "scripts/items/armor/gambeson", "scripts/items/weapons/crossbow" ]
		];
		foreach (c in company)
		{
			entity = this.spawnEntity("scripts/entity/tactical/player", c[0], c[1], c[2], c[3]);
			this.World.getPlayerRoster().add(entity);
			entity.setName(this.getRandomPlayerName());
			entity.setScenarioValues();
			items = entity.getItems();
			items.equip(this.new(c[4]));
			items.equip(this.new(c[5]));
		}

		// Demons: the number comes from the config (DemonTrainingCount). Undead faction, like the attacks.
		// A chosen demon type (training menu) fills the whole enemy side; the mixed pack leaves it random.
		local spec = ::BVDemonNight.TrainingSpec;
		local count = spec != null ? ::BVDemonNight.Config.TrainingSelectedCount : ::BVDemonNight.Config.DemonTrainingCount;
		if (spec != null) ::logInfo("[Demon Night][Training] chosen demon: family=" + spec.Family + " clan=" + spec.Clan + " stage=" + spec.Stage + " x" + count);
		for (local i = 0; i < count; i++)
		{
			if (spec != null) ::BVDemonNight.Spawn.Spec = { Family = spec.Family, Clan = spec.Clan, Stage = spec.Stage };
			entity = this.spawnEntity("scripts/entity/tactical/enemies/demon_night/demon_ordinary", 12, 24, 4, 20);
			::BVDemonNight.Spawn.Spec = null;
			if (entity != null) entity.setFaction(::Const.Faction.Undead);
		}
	}

	function spawnEntity( _script, _minX = 10, _maxX = 28, _minY = 3, _maxY = 28 )
	{
		local x = 0;
		local y = 0;
		// Bounded search: the old endless loop froze the battle when the area was full (15 demons in a 3x4 area).
		local found = false;
		for (local attempt = 0; attempt < 600 && !found; attempt++)
		{
			x = this.Math.rand(_minX, _maxX);
			y = this.Math.rand(_minY, _maxY) - x / 2;
			if (this.Tactical.getTile(x, y).IsOccupiedByActor) continue;
			if (!this.Tactical.getTile(x, y).IsEmpty) this.Tactical.getTile(x, y).removeObject();
			if (this.Tactical.getTile(x, y).IsEmpty) found = true;
		}
		if (!found)
		{
			::logInfo("[Demon Night][Training] no free tile for " + _script + " in the area; skipped");
			return null;
		}
		return this.Tactical.spawnEntity(_script, x, y);
	}

	function initStash()
	{
		this.Stash.clear();
		this.Stash.resize(117);
		this.Stash.setLocked(false);
		this.Stash.add(this.new("scripts/items/weapons/dagger"));
		this.Stash.add(this.new("scripts/items/weapons/hand_axe"));
		this.Stash.add(this.new("scripts/items/weapons/arming_sword"));
	}
});
