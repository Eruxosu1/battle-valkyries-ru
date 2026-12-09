// Demon Night stage II clan ability (TZ 4, Окоморфы). Клан 15. Два проклятия цели.
// Awakened form: more hits, own damage. Numbers are placeholders until balance.
this.demon_clan15_all_seeing_curse_ii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.clan.15.all_seeing_curse_ii",
		Name = "Всевидящее проклятие (пробуждённый)",
		Description = "Всевидящее проклятие, пробуждённая форма (II уровень).",
		Pattern = "single",
		Hits = 2,
		DmgMin = 12,
		DmgMax = 18,
		Cost = 4,
		Fatigue = 10,
		MinRange = 2,
		MaxRange = 4
	}
});
