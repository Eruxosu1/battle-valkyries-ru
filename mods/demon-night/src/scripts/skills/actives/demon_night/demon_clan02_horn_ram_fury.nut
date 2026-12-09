// Demon Night clan ability (TZ 3, stage I). Клан 02. Клановый вариант семейного тарана (имя отличается; см. TZ 3/7).
// Pattern: pounce. Numbers are placeholders until balance.
this.demon_clan02_horn_ram_fury <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.clan.02.horn_ram_fury",
		Name = "Таран рогами ярости",
		Description = "Таран рогами ярости (клановая способность).",
		Pattern = "pounce",
		DmgMin = 16,
		DmgMax = 22,
		Cost = 5,
		Fatigue = 12,
		MinRange = 2,
		MaxRange = 3
	}
});
