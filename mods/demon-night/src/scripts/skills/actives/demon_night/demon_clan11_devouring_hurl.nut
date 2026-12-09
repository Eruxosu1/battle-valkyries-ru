// Demon Night clan ability (TZ 3, stage I). Клан 11. Бросок к цели с поглощением (поглощение позже).
// Pattern: pounce. Numbers are placeholders until balance.
this.demon_clan11_devouring_hurl <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.clan.11.devouring_hurl",
		Name = "Пожирающий бросок",
		Description = "Пожирающий бросок (клановая способность).",
		Pattern = "pounce",
		DmgMin = 14,
		DmgMax = 20,
		Cost = 5,
		Fatigue = 12,
		MinRange = 2,
		MaxRange = 3
	}
});
