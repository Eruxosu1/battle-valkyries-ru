// Demon Night stage II clan ability (TZ 4, Гротескные). Клан 06. Три удара конечностями.
// Awakened form: more hits, own damage. Numbers are placeholders until balance.
this.demon_clan06_many_arms_ii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.clan.06.many_arms_ii",
		Name = "Многорукий удар (пробуждённый)",
		Description = "Многорукий удар, пробуждённая форма (II уровень).",
		Pattern = "twin",
		Hits = 3,
		DmgMin = 10,
		DmgMax = 14,
		Cost = 5,
		Fatigue = 12,
		MinRange = 1,
		MaxRange = 1
	}
});
