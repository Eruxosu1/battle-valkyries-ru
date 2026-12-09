// Demon Night stage II family attack (TZ 4, Флориды). Два облака спор по соседям.
// Awakened form: more hits, own damage. Numbers are placeholders until balance.
this.demon_family_florid_poison_bloom_ii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.attack.florid.poison_bloom_ii",
		Name = "Ядовитое цветение (пробуждённый)",
		Description = "Ядовитое цветение, пробуждённая форма (II уровень).",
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
