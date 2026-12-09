// Demon Night stage II clan ability (TZ 4, Окоморфы). Клан 11. Два укуса пастью.
// Awakened form: more hits, own damage. Numbers are placeholders until balance.
this.demon_clan11_open_abyss_ii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.clan.11.open_abyss_ii",
		Name = "Раскрытая бездна (пробуждённый)",
		Description = "Раскрытая бездна, пробуждённая форма (II уровень).",
		Pattern = "single",
		Hits = 2,
		DmgMin = 14,
		DmgMax = 20,
		Cost = 4,
		Fatigue = 10,
		MinRange = 1,
		MaxRange = 2
	}
});
