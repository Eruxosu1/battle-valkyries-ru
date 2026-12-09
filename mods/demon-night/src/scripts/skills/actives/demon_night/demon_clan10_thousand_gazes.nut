// Demon Night clan ability (TZ 3, stage I). Клан 10. Серия взглядов по одной цели.
// Pattern: twin. Numbers are placeholders until balance.
this.demon_clan10_thousand_gazes <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.clan.10.thousand_gazes",
		Name = "Тысяча взглядов",
		Description = "Тысяча взглядов (клановая способность).",
		Pattern = "twin",
		DmgMin = 10,
		DmgMax = 14,
		Cost = 5,
		Fatigue = 12,
		MinRange = 2,
		MaxRange = 4
	}
});
