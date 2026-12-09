// Demon Night family attack (Окоморфы, stage I). Дистанционный выстрел глазным снарядом.
// Pattern: single. Numbers are placeholders until balance (TZ: balance comes last).
this.demon_family_ocular_eye_lance <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.attack.ocular.eye_lance",
		Name = "Глазное копьё",
		Description = "Глазное копьё (Окоморфы, I уровень).",
		Pattern = "single",
		DmgMin = 14,
		DmgMax = 20,
		Cost = 4,
		Fatigue = 10,
		MinRange = 2,
		MaxRange = 4
	}
});
