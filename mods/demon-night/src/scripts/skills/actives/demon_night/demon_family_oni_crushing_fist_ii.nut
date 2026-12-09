// Demon Night stage II family attack (TZ 4, Они). Два удара кулаком подряд.
// Awakened form: more hits, own damage. Numbers are placeholders until balance.
this.demon_family_oni_crushing_fist_ii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.attack.oni.crushing_fist_ii",
		Name = "Сокрушающий кулак (пробуждённый)",
		Description = "Сокрушающий кулак, пробуждённая форма (II уровень).",
		Pattern = "single",
		Hits = 2,
		DmgMin = 14,
		DmgMax = 22,
		Cost = 5,
		Fatigue = 12,
		MinRange = 1,
		MaxRange = 1
	}
});
