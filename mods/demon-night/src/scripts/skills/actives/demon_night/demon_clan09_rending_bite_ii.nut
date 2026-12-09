// Demon Night stage II clan ability (TZ 4, clan 09). Клан 09. Три укуса подряд.
// Awakened form: more hits, own damage. Numbers are placeholders until balance.
this.demon_clan09_rending_bite_ii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.clan.09.rending_bite_ii",
		Name = "Разрывающий укус ужаса (пробуждённый)",
		Description = "Разрывающий укус ужаса, пробуждённая форма (II уровень).",
		Pattern = "single",
		Hits = 3,
		DmgMin = 14,
		DmgMax = 20,
		Cost = 4,
		Fatigue = 10,
		MinRange = 1,
		MaxRange = 1
	}
});
