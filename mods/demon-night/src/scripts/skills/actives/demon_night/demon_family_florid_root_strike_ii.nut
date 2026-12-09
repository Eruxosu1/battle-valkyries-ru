// Demon Night stage II family attack (TZ 4, Флориды). Два корневых удара снизу.
// Awakened form: more hits, own damage. Numbers are placeholders until balance.
this.demon_family_florid_root_strike_ii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.attack.florid.root_strike_ii",
		Name = "Корневой удар (пробуждённый)",
		Description = "Корневой удар, пробуждённая форма (II уровень).",
		Pattern = "single",
		Hits = 2,
		DmgMin = 12,
		DmgMax = 18,
		Cost = 4,
		Fatigue = 10,
		MinRange = 1,
		MaxRange = 2
	}
});
