// Demon Night clan ability (Цветочный кошмар, TZ 3, stage I). Клан 13. Облако кошмара по соседям (зона позже).
// Pattern: whirl. Numbers are placeholders until balance (TZ: balance comes last).
this.demon_clan13_nightmare_bloom <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.clan.13.nightmare_bloom",
		Name = "Ядовитое цветение кошмара",
		Description = "Ядовитое цветение кошмара (клановая способность).",
		Pattern = "whirl",
		DmgMin = 12,
		DmgMax = 16,
		Cost = 5,
		Fatigue = 12,
		MinRange = 1,
		MaxRange = 1
	}
});
