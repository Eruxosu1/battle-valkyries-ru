// Demon Night stage II family attack (TZ 4, Окоморфы). Два выстрела по помеченной цели.
// Awakened form: more hits, own damage. Numbers are placeholders until balance.
this.demon_family_ocular_target_lock_ii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.attack.ocular.target_lock_ii",
		Name = "Слежение за целью (пробуждённый)",
		Description = "Слежение за целью, пробуждённая форма (II уровень).",
		Pattern = "single",
		Hits = 2,
		DmgMin = 12,
		DmgMax = 18,
		Cost = 4,
		Fatigue = 10,
		MinRange = 1,
		MaxRange = 4
	}
});
