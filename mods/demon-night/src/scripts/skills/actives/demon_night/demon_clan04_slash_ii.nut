// Demon Night stage II clan ability (TZ 4, Они). Клан 04. Два рассечения.
// Awakened form: more hits, own damage. Numbers are placeholders until balance.
this.demon_clan04_slash_ii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.clan.04.slash_ii",
		Name = "Рассечение (пробуждённый)",
		Description = "Рассечение, пробуждённая форма (II уровень).",
		Pattern = "single",
		Hits = 2,
		DmgMin = 14,
		DmgMax = 20,
		Cost = 4,
		Fatigue = 10,
		MinRange = 1,
		MaxRange = 1
	}
});
