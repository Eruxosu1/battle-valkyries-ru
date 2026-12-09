// Demon Night family attack (Гротескные, stage I). Удар щупальцем с досягаемостью 2.
// Pattern: single. Numbers are placeholders until balance (TZ: balance comes last).
this.demon_family_grotesque_tentacle_strike <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.attack.grotesque.tentacle_strike",
		Name = "Щупальцевый удар",
		Description = "Щупальцевый удар (Гротескные, I уровень).",
		Pattern = "single",
		DmgMin = 12,
		DmgMax = 18,
		Cost = 4,
		Fatigue = 10,
		MinRange = 1,
		MaxRange = 2
	}
});
