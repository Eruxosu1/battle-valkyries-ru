// Demon Night stage II clan ability (TZ 4, Они). Клан 03. Два разлома крови.
// Awakened form: more hits, own damage. Numbers are placeholders until balance.
this.demon_clan03_crimson_split_ii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.clan.03.crimson_split_ii",
		Name = "Багровый разлом крови (пробуждённый)",
		Description = "Багровый разлом крови, пробуждённая форма (II уровень).",
		Pattern = "single",
		Hits = 2,
		DmgMin = 18,
		DmgMax = 26,
		Cost = 6,
		Fatigue = 14,
		MinRange = 1,
		MaxRange = 1
	}
});
