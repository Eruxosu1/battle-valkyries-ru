// Demon Night stage II clan ability (TZ 4, clan 09). Клан 09. Два круга по соседним врагам.
// Awakened form: more hits, own damage. Numbers are placeholders until balance.
this.demon_clan09_meat_grinder_ii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.clan.09.meat_grinder_ii",
		Name = "Мясорубка (пробуждённый)",
		Description = "Мясорубка, пробуждённая форма (II уровень).",
		Pattern = "whirl",
		Hits = 2,
		DmgMin = 10,
		DmgMax = 14,
		Cost = 5,
		Fatigue = 12,
		MinRange = 1,
		MaxRange = 1
	}
});
