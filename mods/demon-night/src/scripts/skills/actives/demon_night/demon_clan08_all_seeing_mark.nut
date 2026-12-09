// Demon Night clan ability (TZ 3, stage I). Клан 08. Метка цели (эффект позже).
// Pattern: single. Numbers are placeholders until balance.
this.demon_clan08_all_seeing_mark <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.clan.08.all_seeing_mark",
		Name = "Всевидящая метка",
		Description = "Всевидящая метка (клановая способность).",
		Pattern = "single",
		DmgMin = 10,
		DmgMax = 16,
		Cost = 3,
		Fatigue = 8,
		MinRange = 2,
		MaxRange = 4
	}
});
