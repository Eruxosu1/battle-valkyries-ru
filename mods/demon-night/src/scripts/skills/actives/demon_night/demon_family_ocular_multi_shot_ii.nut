// Demon Night stage II family attack (TZ 4, Окоморфы). Три выстрела подряд.
// Awakened form: more hits, own damage. Numbers are placeholders until balance.
this.demon_family_ocular_multi_shot_ii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.attack.ocular.multi_shot_ii",
		Name = "Множественный выстрел (пробуждённый)",
		Description = "Множественный выстрел, пробуждённая форма (II уровень).",
		Pattern = "twin",
		Hits = 3,
		DmgMin = 10,
		DmgMax = 14,
		Cost = 5,
		Fatigue = 12,
		MinRange = 2,
		MaxRange = 4
	}
});
