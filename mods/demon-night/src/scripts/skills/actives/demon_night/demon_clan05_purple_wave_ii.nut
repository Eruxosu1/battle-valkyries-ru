// Demon Night stage II clan ability (TZ 4, Они). Клан 05. Две волны.
// Awakened form: more hits, own damage. Numbers are placeholders until balance.
this.demon_clan05_purple_wave_ii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.clan.05.purple_wave_ii",
		Name = "Пурпурная волна (пробуждённый)",
		Description = "Пурпурная волна, пробуждённая форма (II уровень).",
		Pattern = "whirl",
		Hits = 2,
		DmgMin = 10,
		DmgMax = 14,
		Cost = 5,
		Fatigue = 12,
		MinRange = 1,
		MaxRange = 1
	}
});
