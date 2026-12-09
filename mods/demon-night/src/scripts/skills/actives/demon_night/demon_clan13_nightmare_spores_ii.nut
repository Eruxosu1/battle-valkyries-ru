// Demon Night stage II clan ability (TZ 4, Флориды). Клан 13. Три залпа спор.
// Awakened form: more hits, own damage. Numbers are placeholders until balance.
this.demon_clan13_nightmare_spores_ii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.clan.13.nightmare_spores_ii",
		Name = "Споры кошмара (пробуждённый)",
		Description = "Споры кошмара, пробуждённая форма (II уровень).",
		Pattern = "twin",
		Hits = 3,
		DmgMin = 10,
		DmgMax = 14,
		Cost = 5,
		Fatigue = 12,
		MinRange = 2,
		MaxRange = 3
	}
});
