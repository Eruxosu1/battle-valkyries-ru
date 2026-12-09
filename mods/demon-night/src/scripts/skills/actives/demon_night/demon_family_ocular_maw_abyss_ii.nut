// Demon Night stage II family attack (TZ 4, Окоморфы). Два укуса раскрывшейся пасти.
// Awakened form: more hits, own damage. Numbers are placeholders until balance.
this.demon_family_ocular_maw_abyss_ii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.attack.ocular.maw_abyss_ii",
		Name = "Пасть бездны (пробуждённый)",
		Description = "Пасть бездны, пробуждённая форма (II уровень).",
		Pattern = "single",
		Hits = 2,
		DmgMin = 16,
		DmgMax = 22,
		Cost = 5,
		Fatigue = 12,
		MinRange = 1,
		MaxRange = 2
	}
});
