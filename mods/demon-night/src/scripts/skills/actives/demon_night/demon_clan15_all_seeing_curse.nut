// Demon Night clan ability (TZ 3, stage I). Клан 15. Проклятие цели (эффект позже).
// Pattern: single. Numbers are placeholders until balance.
this.demon_clan15_all_seeing_curse <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.clan.15.all_seeing_curse",
		Name = "Всевидящее проклятие",
		Description = "Всевидящее проклятие (клановая способность).",
		Pattern = "single",
		DmgMin = 12,
		DmgMax = 18,
		Cost = 4,
		Fatigue = 10,
		MinRange = 2,
		MaxRange = 4
	}
});
