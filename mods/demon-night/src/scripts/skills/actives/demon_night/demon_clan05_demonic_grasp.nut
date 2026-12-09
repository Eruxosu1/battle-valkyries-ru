// Demon Night clan ability (TZ 3, stage I). Захват: цель удерживается (эффект позже).
// Pattern: single. Numbers are placeholders until balance.
this.demon_clan05_demonic_grasp <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.clan.05.demonic_grasp",
		Name = "Демонический захват",
		Description = "Демонический захват (клановая способность).",
		Pattern = "single",
		DmgMin = 12,
		DmgMax = 18,
		Cost = 4,
		Fatigue = 10,
		MinRange = 1,
		MaxRange = 1
	}
});
