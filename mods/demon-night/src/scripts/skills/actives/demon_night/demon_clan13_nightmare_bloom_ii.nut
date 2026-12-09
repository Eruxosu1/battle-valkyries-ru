// Demon Night stage II clan ability (TZ 4, Флориды). Клан 13. Два облака кошмара по соседям.
// Awakened form: more hits, own damage. Numbers are placeholders until balance.
this.demon_clan13_nightmare_bloom_ii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.clan.13.nightmare_bloom_ii",
		Name = "Ядовитое цветение кошмара (пробуждённый)",
		Description = "Ядовитое цветение кошмара, пробуждённая форма (II уровень).",
		Pattern = "whirl",
		Hits = 2,
		DmgMin = 12,
		DmgMax = 16,
		Cost = 5,
		Fatigue = 12,
		MinRange = 1,
		MaxRange = 1
	}
});
