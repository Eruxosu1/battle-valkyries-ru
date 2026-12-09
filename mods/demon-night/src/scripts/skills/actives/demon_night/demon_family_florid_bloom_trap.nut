// Demon Night family attack (Флориды, stage I). Бутон-ловушка (связывание позже).
// Pattern: single. Numbers are placeholders until balance (TZ: balance comes last).
this.demon_family_florid_bloom_trap <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.attack.florid.bloom_trap",
		Name = "Цветочная ловушка",
		Description = "Цветочная ловушка (Флориды, I уровень).",
		Pattern = "single",
		DmgMin = 12,
		DmgMax = 18,
		Cost = 5,
		Fatigue = 12,
		MinRange = 1,
		MaxRange = 1
	}
});
