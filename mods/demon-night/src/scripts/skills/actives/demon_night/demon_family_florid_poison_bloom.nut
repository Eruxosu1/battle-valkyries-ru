// Demon Night family attack (Флориды, stage I). Споры по соседним клеткам (зона яда позже).
// Pattern: whirl. Numbers are placeholders until balance (TZ: balance comes last).
this.demon_family_florid_poison_bloom <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.attack.florid.poison_bloom",
		Name = "Ядовитое цветение",
		Description = "Ядовитое цветение (Флориды, I уровень).",
		Pattern = "whirl",
		DmgMin = 10,
		DmgMax = 14,
		Cost = 5,
		Fatigue = 12,
		MinRange = 1,
		MaxRange = 1
	}
});
