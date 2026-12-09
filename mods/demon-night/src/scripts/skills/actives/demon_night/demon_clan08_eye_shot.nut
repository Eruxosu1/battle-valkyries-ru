// Demon Night clan ability (TZ 3, stage I). Клан 08. Точный выстрел.
// Pattern: single. Numbers are placeholders until balance.
this.demon_clan08_eye_shot <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.clan.08.eye_shot",
		Name = "Глазной выстрел",
		Description = "Глазной выстрел (клановая способность).",
		Pattern = "single",
		DmgMin = 14,
		DmgMax = 20,
		Cost = 4,
		Fatigue = 10,
		MinRange = 2,
		MaxRange = 4
	}
});
