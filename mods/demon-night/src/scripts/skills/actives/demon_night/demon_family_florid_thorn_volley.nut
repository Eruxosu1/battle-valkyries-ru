// Demon Night family attack (Флориды, stage I). Залп шипов на дистанции.
// Pattern: twin. Numbers are placeholders until balance (TZ: balance comes last).
this.demon_family_florid_thorn_volley <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.attack.florid.thorn_volley",
		Name = "Шипастый залп",
		Description = "Шипастый залп (Флориды, I уровень).",
		Pattern = "twin",
		DmgMin = 10,
		DmgMax = 14,
		Cost = 5,
		Fatigue = 12,
		MinRange = 2,
		MaxRange = 4
	}
});
