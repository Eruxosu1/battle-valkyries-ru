// Demon Night stage II clan ability (TZ 4, Они). Клан 03. Два удара когтями.
// Awakened form: more hits, own damage. Numbers are placeholders until balance.
this.demon_clan03_bloody_claws_ii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.clan.03.bloody_claws_ii",
		Name = "Кровавые когти (пробуждённый)",
		Description = "Кровавые когти, пробуждённая форма (II уровень).",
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
