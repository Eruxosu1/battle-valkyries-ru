// Demon Night family attack (Гротескные, stage I). Захват конечностью (удержание позже).
// Pattern: single. Numbers are placeholders until balance (TZ: balance comes last).
this.demon_family_grotesque_organic_grip <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.attack.grotesque.organic_grip",
		Name = "Органический захват",
		Description = "Органический захват (Гротескные, I уровень).",
		Pattern = "single",
		DmgMin = 14,
		DmgMax = 20,
		Cost = 5,
		Fatigue = 12,
		MinRange = 1,
		MaxRange = 1
	}
});
