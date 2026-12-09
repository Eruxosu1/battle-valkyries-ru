// Demon Night family attack (Они, stage I). Прямой удар кулаком.
// Pattern: single. Numbers are placeholders until balance (TZ: balance comes last).
this.demon_family_oni_crushing_fist <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.attack.oni.crushing_fist",
		Name = "Сокрушающий кулак",
		Description = "Сокрушающий кулак (Они, I уровень).",
		Pattern = "single",
		DmgMin = 14,
		DmgMax = 22,
		Cost = 5,
		Fatigue = 12,
		MinRange = 1,
		MaxRange = 1
	}
});
