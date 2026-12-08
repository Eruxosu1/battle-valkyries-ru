// Demon Night clan ability (TZ 3, stage I). ВНИМАНИЕ: название совпадает с семейной атакой Плотоядных; решить, отличаются ли они (см. TZ 3 и 7).
// Numbers are placeholders until balance (TZ: balance comes last). Pattern: single.
this.demon_clan09_rending_bite <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.clan.09.rending_bite",
		Name = "Разрывающий укус",
		Description = "Разрывающий укус (клановая способность).",
		Pattern = "single",
		DmgMin = 14,
		DmgMax = 20,
		Cost = 4,
		Fatigue = 10,
		MinRange = 1,
		MaxRange = 1
	}
});
