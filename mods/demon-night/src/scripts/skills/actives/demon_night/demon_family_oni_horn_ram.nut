// Demon Night family attack (Они, stage I). Таран: подбегает к цели и бьёт рогами.
// Pattern: pounce. Numbers are placeholders until balance (TZ: balance comes last).
this.demon_family_oni_horn_ram <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.attack.oni.horn_ram",
		Name = "Таран рогами",
		Description = "Таран рогами (Они, I уровень).",
		Pattern = "pounce",
		DmgMin = 14,
		DmgMax = 20,
		Cost = 5,
		Fatigue = 12,
		MinRange = 2,
		MaxRange = 3
	}
});
