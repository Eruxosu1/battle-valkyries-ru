// Demon Night family attack (Флориды, stage I). Хлёсткий удар лианой.
// Pattern: single. Numbers are placeholders until balance (TZ: balance comes last).
this.demon_family_florid_vine_whip <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.attack.florid.vine_whip",
		Name = "Хлыст лианы",
		Description = "Хлыст лианы (Флориды, I уровень).",
		Pattern = "single",
		DmgMin = 10,
		DmgMax = 16,
		Cost = 4,
		Fatigue = 10,
		MinRange = 1,
		MaxRange = 2
	}
});
