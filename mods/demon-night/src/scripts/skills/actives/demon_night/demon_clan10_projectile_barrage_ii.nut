// Demon Night stage II clan ability (TZ 4, Окоморфы). Клан 10. Два залпа снарядов.
// Awakened form: more hits, own damage. Numbers are placeholders until balance.
this.demon_clan10_projectile_barrage_ii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.clan.10.projectile_barrage_ii",
		Name = "Град снарядов (пробуждённый)",
		Description = "Град снарядов, пробуждённая форма (II уровень).",
		Pattern = "twin",
		Hits = 2,
		DmgMin = 10,
		DmgMax = 14,
		Cost = 5,
		Fatigue = 12,
		MinRange = 2,
		MaxRange = 4
	}
});
