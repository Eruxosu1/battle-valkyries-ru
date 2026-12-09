// Demon Night stage II family attack (TZ 4, Гротескные). Три разрыва конечностями.
// Awakened form: more hits, own damage. Numbers are placeholders until balance.
this.demon_family_grotesque_multi_rend_ii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.attack.grotesque.multi_rend_ii",
		Name = "Многорукий разрыв (пробуждённый)",
		Description = "Многорукий разрыв, пробуждённая форма (II уровень).",
		Pattern = "twin",
		Hits = 3,
		DmgMin = 10,
		DmgMax = 14,
		Cost = 5,
		Fatigue = 12,
		MinRange = 1,
		MaxRange = 1
	}
});
