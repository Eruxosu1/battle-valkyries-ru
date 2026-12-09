// Demon Night stage II family attack (TZ 4, Они). Два разлома по цели.
// Awakened form: more hits, own damage. Numbers are placeholders until balance.
this.demon_family_oni_crimson_rift_ii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.attack.oni.crimson_rift_ii",
		Name = "Багровый разлом (пробуждённый)",
		Description = "Багровый разлом, пробуждённая форма (II уровень).",
		Pattern = "single",
		Hits = 2,
		DmgMin = 18,
		DmgMax = 26,
		Cost = 6,
		Fatigue = 14,
		MinRange = 1,
		MaxRange = 1
	}
});
