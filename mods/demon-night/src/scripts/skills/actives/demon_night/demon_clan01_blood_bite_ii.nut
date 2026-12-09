// Demon Night stage II clan ability (TZ 4, clan 01). Клан 01. Два укуса подряд.
// Awakened form: more hits, own damage. Numbers are placeholders until balance.
this.demon_clan01_blood_bite_ii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.clan.01.blood_bite_ii",
		Name = "Кровавый укус (пробуждённый)",
		Description = "Кровавый укус, пробуждённая форма (II уровень).",
		Pattern = "single",
		Hits = 2,
		DmgMin = 12,
		DmgMax = 18,
		Cost = 4,
		Fatigue = 10,
		MinRange = 1,
		MaxRange = 1
	}
});
