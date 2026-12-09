// Demon Night stage II clan ability (TZ 4, Окоморфы). Клан 14. Два разлома у цели.
// Awakened form: more hits, own damage. Numbers are placeholders until balance.
this.demon_clan14_gaze_rift_ii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.clan.14.gaze_rift_ii",
		Name = "Глазастый разлом (пробуждённый)",
		Description = "Глазастый разлом, пробуждённая форма (II уровень).",
		Pattern = "single",
		Hits = 2,
		DmgMin = 14,
		DmgMax = 20,
		Cost = 5,
		Fatigue = 12,
		MinRange = 2,
		MaxRange = 3
	}
});
