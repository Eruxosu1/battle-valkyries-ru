// Demon Night clan ability (TZ 3, stage I). Клан 14. Разлом пространства у цели.
// Pattern: single. Numbers are placeholders until balance.
this.demon_clan14_gaze_rift <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.clan.14.gaze_rift",
		Name = "Глазастый разлом",
		Description = "Глазастый разлом (клановая способность).",
		Pattern = "single",
		DmgMin = 14,
		DmgMax = 20,
		Cost = 5,
		Fatigue = 12,
		MinRange = 2,
		MaxRange = 3
	}
});
