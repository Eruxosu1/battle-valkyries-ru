// Demon Night clan ability (TZ 3, stage I). Клан 10. Залп снарядов.
// Pattern: twin. Numbers are placeholders until balance.
this.demon_clan10_projectile_barrage <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.clan.10.projectile_barrage",
		Name = "Град снарядов",
		Description = "Град снарядов (клановая способность).",
		Pattern = "twin",
		DmgMin = 10,
		DmgMax = 14,
		Cost = 5,
		Fatigue = 12,
		MinRange = 2,
		MaxRange = 4
	}
});
