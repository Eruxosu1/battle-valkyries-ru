// Demon Night family attack (Флориды, stage I). Удар корнем снизу.
// Pattern: single. Numbers are placeholders until balance (TZ: balance comes last).
this.demon_family_florid_root_strike <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.attack.florid.root_strike",
		Name = "Корневой удар",
		Description = "Корневой удар (Флориды, I уровень).",
		Pattern = "single",
		DmgMin = 12,
		DmgMax = 18,
		Cost = 4,
		Fatigue = 10,
		MinRange = 1,
		MaxRange = 2
	}
});
