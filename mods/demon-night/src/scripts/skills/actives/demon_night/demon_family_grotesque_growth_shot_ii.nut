// Demon Night stage II family attack (TZ 4, Гротескные). Два наростовых выстрела на дистанции.
// Awakened form: more hits, own damage. Numbers are placeholders until balance.
this.demon_family_grotesque_growth_shot_ii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.attack.grotesque.growth_shot_ii",
		Name = "Выстрел наростом (пробуждённый)",
		Description = "Выстрел наростом, пробуждённая форма (II уровень).",
		Pattern = "single",
		Hits = 2,
		DmgMin = 14,
		DmgMax = 20,
		Cost = 4,
		Fatigue = 10,
		MinRange = 2,
		MaxRange = 4
	}
});
