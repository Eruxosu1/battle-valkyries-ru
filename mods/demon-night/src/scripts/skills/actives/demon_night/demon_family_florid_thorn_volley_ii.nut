// Demon Night stage II family attack (TZ 4, Флориды). Три шипа подряд на дистанции.
// Awakened form: more hits, own damage. Numbers are placeholders until balance.
this.demon_family_florid_thorn_volley_ii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.attack.florid.thorn_volley_ii",
		Name = "Шипастый залп (пробуждённый)",
		Description = "Шипастый залп, пробуждённая форма (II уровень).",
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
