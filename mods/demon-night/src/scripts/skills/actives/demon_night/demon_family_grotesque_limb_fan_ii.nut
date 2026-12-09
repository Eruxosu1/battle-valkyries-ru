// Demon Night stage II family attack (TZ 4, Гротескные). Два веерных круга конечностями.
// Awakened form: more hits, own damage. Numbers are placeholders until balance.
this.demon_family_grotesque_limb_fan_ii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.attack.grotesque.limb_fan_ii",
		Name = "Веер конечностей (пробуждённый)",
		Description = "Веер конечностей, пробуждённая форма (II уровень).",
		Pattern = "whirl",
		Hits = 2,
		DmgMin = 10,
		DmgMax = 14,
		Cost = 5,
		Fatigue = 12,
		MinRange = 1,
		MaxRange = 1
	}
});
