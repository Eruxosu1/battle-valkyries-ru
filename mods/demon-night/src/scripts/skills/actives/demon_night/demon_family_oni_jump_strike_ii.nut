// Demon Night stage II family attack (TZ 4, Они). Прыжок и второй удар при приземлении.
// Awakened form: more hits, own damage. Numbers are placeholders until balance.
this.demon_family_oni_jump_strike_ii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.attack.oni.jump_strike_ii",
		Name = "Удар с прыжка (пробуждённый)",
		Description = "Удар с прыжка, пробуждённая форма (II уровень).",
		Pattern = "pounce",
		Hits = 2,
		DmgMin = 16,
		DmgMax = 22,
		Cost = 5,
		Fatigue = 12,
		MinRange = 2,
		MaxRange = 3
	}
});
