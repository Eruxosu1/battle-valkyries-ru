// Demon Night stage II clan ability (TZ 4, Окоморфы). Клан 08. Два точных выстрела.
// Awakened form: more hits, own damage. Numbers are placeholders until balance.
this.demon_clan08_eye_shot_ii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.clan.08.eye_shot_ii",
		Name = "Глазной выстрел (пробуждённый)",
		Description = "Глазной выстрел, пробуждённая форма (II уровень).",
		Pattern = "single",
		Hits = 2,
		DmgMin = 14,
		DmgMax = 20,
		Cost = 4,
		Fatigue = 10,
		MinRange = 2,
		MaxRange = 4
	}
});
