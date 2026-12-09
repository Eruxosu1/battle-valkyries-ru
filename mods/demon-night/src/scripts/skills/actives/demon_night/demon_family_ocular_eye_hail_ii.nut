// Demon Night stage II family attack (TZ 4, Окоморфы). Два залпа глаз.
// Awakened form: more hits, own damage. Numbers are placeholders until balance.
this.demon_family_ocular_eye_hail_ii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.attack.ocular.eye_hail_ii",
		Name = "Град глаз (пробуждённый)",
		Description = "Град глаз, пробуждённая форма (II уровень).",
		Pattern = "twin",
		Hits = 2,
		DmgMin = 10,
		DmgMax = 14,
		Cost = 5,
		Fatigue = 12,
		MinRange = 2,
		MaxRange = 4
	}
});
