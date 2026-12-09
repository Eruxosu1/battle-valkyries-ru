// Demon Night stage II clan ability (TZ 4, Окоморфы). Клан 10. Три взгляда по одной цели.
// Awakened form: more hits, own damage. Numbers are placeholders until balance.
this.demon_clan10_thousand_gazes_ii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.clan.10.thousand_gazes_ii",
		Name = "Тысяча взглядов (пробуждённый)",
		Description = "Тысяча взглядов, пробуждённая форма (II уровень).",
		Pattern = "twin",
		Hits = 3,
		DmgMin = 10,
		DmgMax = 14,
		Cost = 5,
		Fatigue = 12,
		MinRange = 2,
		MaxRange = 4
	}
});
