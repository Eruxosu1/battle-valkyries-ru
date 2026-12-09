// Demon Night clan ability (TZ 3, stage I). Быстрый выпад.
// Pattern: single. Numbers are placeholders until balance.
this.demon_clan04_slash <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.clan.04.slash",
		Name = "Рассечение",
		Description = "Рассечение (клановая способность).",
		Pattern = "single",
		DmgMin = 14,
		DmgMax = 20,
		Cost = 4,
		Fatigue = 10,
		MinRange = 1,
		MaxRange = 1
	}
});
