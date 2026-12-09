// Demon Night clan ability (TZ 3, stage I). Удар, пробивающий защиту.
// Pattern: single. Numbers are placeholders until balance.
this.demon_clan02_piercing_blow <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.clan.02.piercing_blow",
		Name = "Пробивной удар",
		Description = "Пробивной удар (клановая способность).",
		Pattern = "single",
		DmgMin = 18,
		DmgMax = 24,
		Cost = 5,
		Fatigue = 12,
		MinRange = 1,
		MaxRange = 1
	}
});
