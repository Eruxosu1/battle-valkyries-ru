// Demon Night stage II family attack (TZ 4, Гротескные). Захват и второе сжатие.
// Awakened form: more hits, own damage. Numbers are placeholders until balance.
this.demon_family_grotesque_organic_grip_ii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.attack.grotesque.organic_grip_ii",
		Name = "Органический захват (пробуждённый)",
		Description = "Органический захват, пробуждённая форма (II уровень).",
		Pattern = "single",
		Hits = 2,
		DmgMin = 14,
		DmgMax = 20,
		Cost = 5,
		Fatigue = 12,
		MinRange = 1,
		MaxRange = 1
	}
});
