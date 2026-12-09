// Demon Night family attack (Окоморфы, stage I). Выстрел по помеченной цели (бонус точности позже).
// Pattern: single. Numbers are placeholders until balance (TZ: balance comes last).
this.demon_family_ocular_target_lock <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.attack.ocular.target_lock",
		Name = "Слежение за целью",
		Description = "Слежение за целью (Окоморфы, I уровень).",
		Pattern = "single",
		DmgMin = 12,
		DmgMax = 18,
		Cost = 4,
		Fatigue = 10,
		MinRange = 1,
		MaxRange = 4
	}
});
