// Demon Night family attack (Гротескные, stage I). Дистанционный выстрел органическим наростом.
// Pattern: single. Numbers are placeholders until balance (TZ: balance comes last).
this.demon_family_grotesque_growth_shot <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.attack.grotesque.growth_shot",
		Name = "Выстрел наростом",
		Description = "Выстрел наростом (Гротескные, I уровень).",
		Pattern = "single",
		DmgMin = 14,
		DmgMax = 20,
		Cost = 4,
		Fatigue = 10,
		MinRange = 2,
		MaxRange = 4
	}
});
