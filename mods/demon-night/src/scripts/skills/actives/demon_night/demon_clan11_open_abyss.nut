// Demon Night clan ability (TZ 3, stage I). Клан 11. Укус пастью, досягаемость 2.
// Pattern: single. Numbers are placeholders until balance.
this.demon_clan11_open_abyss <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.clan.11.open_abyss",
		Name = "Раскрытая бездна",
		Description = "Раскрытая бездна (клановая способность).",
		Pattern = "single",
		DmgMin = 14,
		DmgMax = 20,
		Cost = 4,
		Fatigue = 10,
		MinRange = 1,
		MaxRange = 2
	}
});
