// Demon Night clan ability (TZ 3, stage I). Клан 15. Мощный выстрел.
// Pattern: single. Numbers are placeholders until balance.
this.demon_clan15_eye_of_ruin <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.clan.15.eye_of_ruin",
		Name = "Око разрушения",
		Description = "Око разрушения (клановая способность).",
		Pattern = "single",
		DmgMin = 18,
		DmgMax = 24,
		Cost = 6,
		Fatigue = 14,
		MinRange = 2,
		MaxRange = 4
	}
});
