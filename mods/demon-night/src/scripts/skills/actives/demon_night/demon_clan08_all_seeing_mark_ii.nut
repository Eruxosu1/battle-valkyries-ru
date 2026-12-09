// Demon Night stage II clan ability (TZ 4, Окоморфы). Клан 08. Два метки цели.
// Awakened form: more hits, own damage. Numbers are placeholders until balance.
this.demon_clan08_all_seeing_mark_ii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.clan.08.all_seeing_mark_ii",
		Name = "Всевидящая метка (пробуждённый)",
		Description = "Всевидящая метка, пробуждённая форма (II уровень).",
		Pattern = "single",
		Hits = 2,
		DmgMin = 10,
		DmgMax = 16,
		Cost = 3,
		Fatigue = 8,
		MinRange = 2,
		MaxRange = 4
	}
});
