// Demon Night stage II clan ability (TZ 4, Окоморфы). Клан 11. Бросок и второй удар.
// Awakened form: more hits, own damage. Numbers are placeholders until balance.
this.demon_clan11_devouring_hurl_ii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.clan.11.devouring_hurl_ii",
		Name = "Пожирающий бросок (пробуждённый)",
		Description = "Пожирающий бросок, пробуждённая форма (II уровень).",
		Pattern = "pounce",
		Hits = 2,
		DmgMin = 14,
		DmgMax = 20,
		Cost = 5,
		Fatigue = 12,
		MinRange = 2,
		MaxRange = 3
	}
});
