// Demon Night stage II family attack (TZ 4, Флориды). Ловушка и второй удар бутоном.
// Awakened form: more hits, own damage. Numbers are placeholders until balance.
this.demon_family_florid_bloom_trap_ii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.attack.florid.bloom_trap_ii",
		Name = "Цветочная ловушка (пробуждённый)",
		Description = "Цветочная ловушка, пробуждённая форма (II уровень).",
		Pattern = "single",
		Hits = 2,
		DmgMin = 12,
		DmgMax = 18,
		Cost = 5,
		Fatigue = 12,
		MinRange = 1,
		MaxRange = 1
	}
});
