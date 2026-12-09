// Demon Night stage II family attack (TZ 4, Они). Два размашистых круга.
// Awakened form: more hits, own damage. Numbers are placeholders until balance.
this.demon_family_oni_wide_swing_ii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.attack.oni.wide_swing_ii",
		Name = "Размашистый удар (пробуждённый)",
		Description = "Размашистый удар, пробуждённая форма (II уровень).",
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
