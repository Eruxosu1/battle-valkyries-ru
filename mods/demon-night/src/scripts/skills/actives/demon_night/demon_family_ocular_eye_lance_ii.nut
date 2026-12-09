// Demon Night stage II family attack (TZ 4, Окоморфы). Два глазных снаряда подряд.
// Awakened form: more hits, own damage. Numbers are placeholders until balance.
this.demon_family_ocular_eye_lance_ii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.attack.ocular.eye_lance_ii",
		Name = "Глазное копьё (пробуждённый)",
		Description = "Глазное копьё, пробуждённая форма (II уровень).",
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
