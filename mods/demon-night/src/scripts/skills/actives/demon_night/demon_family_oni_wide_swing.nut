// Demon Night family attack (Они, stage I). Широкая дуга по всем врагам рядом.
// Pattern: whirl. Numbers are placeholders until balance (TZ: balance comes last).
this.demon_family_oni_wide_swing <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.attack.oni.wide_swing",
		Name = "Размашистый удар",
		Description = "Размашистый удар (Они, I уровень).",
		Pattern = "whirl",
		DmgMin = 10,
		DmgMax = 14,
		Cost = 5,
		Fatigue = 12,
		MinRange = 1,
		MaxRange = 1
	}
});
