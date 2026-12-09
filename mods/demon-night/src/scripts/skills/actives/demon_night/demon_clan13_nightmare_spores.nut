// Demon Night clan ability (Цветочный кошмар, TZ 3, stage I). Клан 13. Споры на дистанции.
// Pattern: twin. Numbers are placeholders until balance (TZ: balance comes last).
this.demon_clan13_nightmare_spores <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.clan.13.nightmare_spores",
		Name = "Споры кошмара",
		Description = "Споры кошмара (клановая способность).",
		Pattern = "twin",
		DmgMin = 10,
		DmgMax = 14,
		Cost = 5,
		Fatigue = 12,
		MinRange = 2,
		MaxRange = 3
	}
});
