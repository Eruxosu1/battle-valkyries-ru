// Demon Night clan ability (TZ 3, stage I). Клан 06. Два удара конечностями по одной цели.
// Pattern: twin. Numbers are placeholders until balance.
this.demon_clan06_many_arms <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.clan.06.many_arms",
		Name = "Многорукий удар",
		Description = "Многорукий удар (клановая способность).",
		Pattern = "twin",
		DmgMin = 10,
		DmgMax = 14,
		Cost = 5,
		Fatigue = 12,
		MinRange = 1,
		MaxRange = 1
	}
});
