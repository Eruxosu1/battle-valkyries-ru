// Demon Night family attack (Гротескные, stage I). Две конечности рвут цель.
// Pattern: twin. Numbers are placeholders until balance (TZ: balance comes last).
this.demon_family_grotesque_multi_rend <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.attack.grotesque.multi_rend",
		Name = "Многорукий разрыв",
		Description = "Многорукий разрыв (Гротескные, I уровень).",
		Pattern = "twin",
		DmgMin = 10,
		DmgMax = 14,
		Cost = 5,
		Fatigue = 12,
		MinRange = 1,
		MaxRange = 1
	}
});
