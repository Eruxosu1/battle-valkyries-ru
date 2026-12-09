// Demon Night family attack (Они, stage I). Тяжёлый удар вниз, багровая трещина.
// Pattern: single. Numbers are placeholders until balance (TZ: balance comes last).
this.demon_family_oni_crimson_rift <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.attack.oni.crimson_rift",
		Name = "Багровый разлом",
		Description = "Багровый разлом (Они, I уровень).",
		Pattern = "single",
		DmgMin = 18,
		DmgMax = 26,
		Cost = 6,
		Fatigue = 14,
		MinRange = 1,
		MaxRange = 1
	}
});
