// Data-driven tuning. Values mirror docs/SPEC.md. Change here, not in code.
::BVDemonNight.Config <- {
	AttackIntervalNights = 2,
	NearCityTiles = 6,
	RegionLeaveHours = 12,
	MinNightLeftFraction = 0.25,
	BattleRounds = 25,          // dawn at the start of round BattleRounds + 1
	MoonRetreatRound = 22,
	ShadowPerValkyrie = 2,
	ShadowCap = 12,
	MaxEnemiesOnMap = 28,
	WaveRounds = [1, 6, 11, 16],
	ScaleCapNight = 30,
	ScalePerNight = 0.04,
	Stages = [
		{ ID = "S1", MinNight = 1,  MaxNight = 3 },
		{ ID = "S2", MinNight = 4,  MaxNight = 7 },
		{ ID = "S3", MinNight = 8,  MaxNight = 14 },
		{ ID = "S4", MinNight = 15, MaxNight = 9999 }
	],
	// Moons by night in S3: [minNight, count]
	MoonCountByNight = [ [8, 1], [10, 2], [12, 3], [14, 4] ],
	Moons = [
		"enmu", "rui", "kaigaku", "daki", "gyutaro",          // lower
		"hantengu", "gyokko", "akaza", "doma", "kokushibo"   // upper
	],
	// VERIFY real names via ::Const.World.TerrainType before use (ARCHITECTURE 5).
	RegionByTerrain = {
		winter = [ "Snow", "SnowAndForest", "Tundra" ],
		green = [ "Plains", "Farmland", "Forest", "LeaveForest", "AutumnForest", "Hills", "Swamp" ],
		desert = [ "Desert", "Oasis", "Steppe" ],
		neutral = [ "Mountains", "Shore", "Ocean", "Impassable", "Urban" ]
	},
	FlagPrefix = "mod_bv_demon_night."
};
