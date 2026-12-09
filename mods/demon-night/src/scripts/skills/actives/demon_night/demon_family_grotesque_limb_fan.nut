// Demon Night family attack (Гротескные, stage I). Удар всеми конечностями по соседям.
// Pattern: whirl. Numbers are placeholders until balance (TZ: balance comes last).
this.demon_family_grotesque_limb_fan <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.attack.grotesque.limb_fan",
		Name = "Веер конечностей",
		Description = "Веер конечностей (Гротескные, I уровень).",
		Pattern = "whirl",
		DmgMin = 10,
		DmgMax = 14,
		Cost = 5,
		Fatigue = 12,
		MinRange = 1,
		MaxRange = 1
	}
});
