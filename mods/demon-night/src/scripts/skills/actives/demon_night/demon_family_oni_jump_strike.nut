// Demon Night family attack (Они, stage I). Прыжок и удар приземлением.
// Pattern: pounce. Numbers are placeholders until balance (TZ: balance comes last).
this.demon_family_oni_jump_strike <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.attack.oni.jump_strike",
		Name = "Удар с прыжка",
		Description = "Удар с прыжка (Они, I уровень).",
		Pattern = "pounce",
		DmgMin = 16,
		DmgMax = 22,
		Cost = 5,
		Fatigue = 12,
		MinRange = 2,
		MaxRange = 3
	}
});
