// Data-driven tuning. Mirrors docs/SPEC.md and docs/COMBAT_RULES.md. Change values here, not in code.
::BVDemonNight.Config <- {
	// Defaults for MSU settings (used when MSU has no stored value).
	Settings = {
		EnableDemonNight = true,
		DryRun = true,               // true = only log decisions (milestone 1). Milestone 2 turns spawning on.
		AttackIntervalNights = 2,
		AttackStartDay = 30,         // no attacks before this game day (rule from design review)
		RequireValkyrie = true,      // attacks only if the company owns at least one Battle Valkyrie (roster or reserve)
		NearCityTiles = 6,
		RegionLeaveHours = 12,
		DebugLog = true,
		DebugProbe = true,           // dump game constants/class lists to log.html once per session
		DebugDamageMeter = false,    // per-round damage log (calibration of demon HP/caps)
		DebugForceNight = 0          // >0: next nightfall behaves as night N and always attacks
	},
	// Ordinary demons: fixed HP cap, no HP inflation. Escalation comes from smarter AI, squads and evolution.
	OrdinaryHPMax = 1100,
	HPVariance = 0.15,                // start hit points: planned value +-15% per demon
	AwakenStatMult = 1.10,            // awakening: all stats except hit points
	EvolveStatMult = 1.15,            // evolution: all stats except hit points, on top of the awakening
	FxEnabled = true,             // visual effects: movement, strikes, demon death (systems/fx.nut)
	OrdinaryXPMult = 1.0,         // extra factor on top of the HP ratio (see demon_ordinary onInit)         // experience for killing an ordinary demon = the inherited (zombie knight) value x this
	// Evolution into "Nachzehrer" (feeds on fallen bodies). Only in battles where demons are being pushed back.
	EvolveWhenPushedBack = true,
	// Attack deployment: ring around the company, not visible on the first turn.
	SpawnRingTiles = [ 8, 14 ],   // VERIFY: distance from company; closer than 8 is too close, further than 14 too far
	SpawnHiddenFromPlayer = true,
	// Upper moons (6), fixed names, in rank order. Kaigaku is 6th after Daki and Gyutaro died (design review).
	UpperMoonNames = [ "Кокушибо", "Доума", "Аказа", "Накиме", "Гёкко", "Кайгаку" ],
	// Lower moon names: 50 pool. A lower slot gets a random name that is not alive and not retired.
	// A name is retired when its lower moon dies, so that name never returns in this save.
	LowerMoonSlots = 6,
	LowerMoonNamePool = [ "Багряный Колокольчик", "Багряный перезвон", "Багряная Хризантема", "Багровая Провидица", "Багровая Орхидея", "Ледяная Вуаль", "Пустоцвет", "Ворона с пустым взглядом", "Нефритовая Вдова", "Лютера", "Лиловая Призрачница", "Багряный Рог", "Шион, Чёрный цветок", "Серебряный Шип", "Веспера", "Фиолетовая Моль", "Зловещее Око", "Ёруха" ],   // from the portrait set (папка портреты); 18 names
	// World-map attack party (stage 2b).
	DemonPartyScript = "scripts/entity/world/parties/battle_valkyries_disaster_party", // BV pursuit party (disaster wheel). The enemy test party is STATIONARY and ignores intercept orders.
	DemonFaction = "Undead",          // ::Const.FactionType name (design choice, confirm)
	DemonSpeedMult = 1.6,             // multiplier on ::Const.World.MovementSettings.Speed
	DemonWorldRing = [ 4, 8 ],        // tiles from the company on the world map (same as the disaster wheel)
	DemonTroopPlaceholder = "DemonOrdinary", // world-party troop: registered at runtime by systems/demon_world.nut (Script = demon_ordinary)
	TrainingScenarioEnabled = true,   // adds the "Тренировка демонов" origin to the scenario list
	TrainingBattleEnabled = true,     // adds the training battle (id 50) to the "Выбор сценария" list
	DemonTrainingCount = 6,           // demons placed in the training battle
	// Far shot (stage 3): share of ordinary demons that carry it, wait rounds, reach in tiles.
	DemonMovePool = 4,                // separate movement points per round (designer: attack uses AP, movement a pool)
	DemonRangedChance = 25,           // percent of ordinary demons
	DemonRangedMinChance = 25,        // ranged demons do not shoot at a target they hit less often than this (percent), unless desperate
	DemonStatSpread = 0.2,            // each demon's stat = company base x random(1 - 0.2 .. 1 + 0.2)
	DemonStatTopN = 3,                // the base is the average of the N strongest valkyries
	DemonStatLagSwap = 30,            // company melee minus ranged at or above this swaps the ranged demon's stats
	DemonRangedWaitRounds = 0,        // 0: ranged demons fire from round 1 (designer decision, TACTICS.md section 13)
	DemonRangedMaxRange = 12,         // tiles
	DemonRevealOnShot = false,        // false: a demon that shoots from the dark stays hidden (vanilla archers are revealed)
	DemonAIVerbose = true,            // true: vanilla AI writes "* name: ..." lines (which behaviour each unit chose); test builds only
	DemonCustomAgent = true,          // true: demons use scripts/ai/tactical/agents/demon_night_agent; false: vanilla zombie_knight agent
	DemonRangedIdealRange = 8,       // tiles the AI keeps from its target (hooks/demon_ranged_ai.nut)
	// Per-round damage cap, share of max HP lost in one round (systems/demon_damage_cap.nut).
	DemonRoundCap = { Wild = 0.40, Ordinary = 0.33, Awakened = 0.25, Lower = 0.25, Upper = 0.20, Muzan = 0.15 },
	// Early ranged fire and the ineffectiveness test (TACTICS.md section 13). Not implemented yet.
	RangedIneffectiveShare = 0.15,    // ranged damage in the first 3-4 rounds below 15% of total enemy HP => melee supports
	RangedEarlyRounds = 4,            // rounds over which the ineffectiveness test is taken
	// Movement and attack skills (TACTICS.md section 14). Not implemented yet.
	DemonMoveSkillsOrdinary = [ 2, 4 ],
	DemonMoveSkillsLower = 6,
	DemonMoveSkillsUpper = 8,
	DemonMoveSkillsMuzan = 10,
	DemonAttackPoolMin = 20,
	DemonAttackPoolMax = 30,
	DemonAttackPerDemonMax = 6,
	DemonRangedPerDemon = [ 2, 3 ],
	DemonRangedFamilies = 10,        // ranged families, 2-3 skills each (TACTICS.md section 13.1)
	DemonSpecialSkillsLower = 1,     // unique (special) skills per tier, added later with the full pool
	DemonSpecialSkillsUpper = 3,
	DemonSpecialSkillsMuzan = 6,
	// Tactical unit placed by the ambush: the demon entity (no weapons, own skills). Missing file = placed=0 in the log.
	DemonTacticalScript = "scripts/entity/tactical/enemies/demon_night/demon_ordinary",
	// Ambush (tactical stage). The world party keeps a few vanilla troops for the map and fight; the rest of the
	// squad is placed around the company's units when the battle starts (surround, not a wall).
	DemonVanillaTroops = 2,
	// Darkness (docs/TACTICS.md): in a demon battle the company sees only this many tiles. Everything beyond is black.
	BattleVision = 4,
	// Ambush units start HIDDEN: distance from the NEAREST company unit must be > BattleVision. Placed by compass
	// sectors around the company's centre, so the company is surrounded as a group, not each unit in a line.
	AmbushHideDist = [ 5, 7 ],
	AmbushSectors = 8,
	// Vision roll per demon battle (design decision): 75% BattleVision (4), 25% BattleVisionShort (3).
	BattleVisionShort = 3,
	BattleVisionShortChance = 25,   // percent
	// Reserved for the demon AI (milestone 3, see docs/TACTICS.md). Not used by code yet.
	RangedDemonRange = 12,            // ranged demons shoot from this far, out of sight
	RangedHoldRounds = 6,             // ranged demons hold fire/position this many rounds to force the company to split
	RangedInefficientHitRate = 0.25,  // below this share of useful hits over 2 rounds -> switch to melee pressure
	IsolatedTargetRadius = 3,         // a company unit with no ally within this radius is "isolated" (prey)
	PounceGroup = [ 2, 4 ],           // demons that jump one isolated target together, then vanish into the dark
	AmbushFaction = "Undead",         // ::Const.Faction name, same as the world party
	MovementRecon = false,
	TestMovePack = true,              // test: every demon placed gets one unique movement skill (systems/movement_pack.nut)
	DemonTrainingCount = 8,           // 8 demons x 2 movement skills = all 15 covered in one battle (the 16-demon battle froze while loading)             // training battle only: logs setTile / action point behaviour once (systems/movement_recon.nut)
	BattleRounds = 25,          // dawn at the start of round BattleRounds + 1
	MoonRetreatRound = 24,       // upper moons start fleeing on round 24: invulnerable and escape 100% (design review)
	DawnRound = 25,              // surviving to round 25 = company victory, remaining demons die (lower moons only if caught)
	// Difficulty ramp: demon HP multiplier. Ordinary demons scale with company strength; moons and Muzan are fixed bosses.
	HPScale = { StartDay = 30, StartMult = 0.6, FullDay = 75, FullMult = 1.0 },
	// Shadow valkyries copy the player's valkyrie level, stats, skills, own equipment and named weapons at spawn time.
	ShadowCopiesPlayer = true,
	ShadowCopyNamedWeapons = true,
	// Late game: chance of a second upper moon in one attack (design review: 10-15%, late game only).
	DoubleUpperFromDay = 300,
	DoubleUpperChance = 0.12,
	// Moons remember which valkyries hurt them and prioritise those next time (persists in world flags).
	MoonMemory = true,
	ShadowPerValkyrie = 2,
	ShadowCap = 12,
	MaxEnemiesOnMap = 28,
	WaveRounds = [1, 6, 11, 16],
	ScaleCapNight = 30,
	ScalePerNight = 0.04,
	MuzanNight = 15,
	Stages = [
		{ ID = "S1", MinNight = 1,  MaxNight = 3 },
		{ ID = "S2", MinNight = 4,  MaxNight = 7 },
		{ ID = "S3", MinNight = 8,  MaxNight = 14 },
		{ ID = "S4", MinNight = 15, MaxNight = 9999 }
	],
	// Moons by night in S3: [minNight, count]; S4 = all moons. Order of Moons[] = order of appearance (lower first).
	MoonCountByNight = [ [8, 1], [10, 2], [12, 4], [14, 6] ],
	// 12 ranks as in canon: Upper 6 (rank 6 = duo of two bodies) + Lower 6. Placeholder = name to be confirmed by the user.
	Moons = [
		{ Key = "lower_6", Rank = "Lower 6", Name = "Kaigaku",   Bodies = 1, Placeholder = false },
		{ Key = "lower_5", Rank = "Lower 5", Name = "Rui",       Bodies = 1, Placeholder = false },
		{ Key = "lower_4", Rank = "Lower 4", Name = "Lower Moon Four", Bodies = 1, Placeholder = true },
		{ Key = "lower_3", Rank = "Lower 3", Name = "Lower Moon Three", Bodies = 1, Placeholder = true },
		{ Key = "lower_2", Rank = "Lower 2", Name = "Lower Moon Two",  Bodies = 1, Placeholder = true },
		{ Key = "lower_1", Rank = "Lower 1", Name = "Enmu",      Bodies = 1, Placeholder = false },
		{ Key = "upper_6", Rank = "Upper 6", Name = "Daki and Gyutaro", Bodies = 2, Placeholder = false },
		{ Key = "upper_5", Rank = "Upper 5", Name = "Gyokko",    Bodies = 1, Placeholder = false },
		{ Key = "upper_4", Rank = "Upper 4", Name = "Hantengu",  Bodies = 1, Placeholder = false },
		{ Key = "upper_3", Rank = "Upper 3", Name = "Akaza",     Bodies = 1, Placeholder = false },
		{ Key = "upper_2", Rank = "Upper 2", Name = "Doma",      Bodies = 1, Placeholder = false },
		{ Key = "upper_1", Rank = "Upper 1", Name = "Kokushibo", Bodies = 1, Placeholder = false }
	],
	// VERIFY real names with the probe log (::Const.World.TerrainType) before trusting. Unknown names are logged once.
	RegionByTerrain = {
		winter = [ "Snow", "SnowyForest", "Tundra" ],
		green = [ "Plains", "Farmland", "Forest", "LeaveForest", "AutumnForest", "Hills", "Swamp", "SwampForest", "SwampGreen" ],
		desert = [ "Desert", "Oasis", "Steppe", "Badlands" ],
		neutral = [ "Mountains", "Shore", "Ocean", "Impassable", "Urban" ]
	},
	// A damage source counts as "valkyrie-lethal" (can kill demons) when its item ID starts with this prefix,
	// or the skill is a Battle Valkyries managed runtime skill. See docs/COMBAT_RULES.md.
	// Item ID prefixes of Battle Valkyries signature weapons (log: Gungnir = mod_battle_valkyries.item.grail_gungnir).
	SignatureWeaponIDPrefixes = [ "mod_battle_valkyries.weapon.", "mod_battle_valkyries.item.grail_" ],
	// Valkyrie skill IDs that count as lethal (filled from the [o] diagnostics in the damage meter log).
	ValkyrieSkillIDs = [],
	FlagPrefix = "mod_bv_demon_night.",
	// --- Profiles, skills and sprites (TZ 9/10) ---
	UseProfileSkills = true,          // true: skills come from the demon profile (family + clan + stage); false: the old test skills
	DemonClanChance = 40,             // percent of demons spawned outside the test battles that are clan demons (the rest are wild)
	TrainingSelectedCount = 4,        // demons placed when a specific demon is chosen in the training menu
	UseDemonSprites = true,           // use the portraits listed in config/demon_sprites.nut (falls back to the zombie knight art)
	DemonSpriteScale = 1.0,           // size of the demon bust sprite (tune after the first look in game)
	DemonSpriteOffsetY = 0            // vertical shift of the bust, pixels: raised so the feet stay above the tile (tune: +/-)
	DemonSpriteFlip = true,           // mirror the demon bust horizontally so it faces the player side (flip if it still looks away)
};
