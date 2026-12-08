// Demon Night clan ability (TZ 3, stage I). Удар по всем врагам рядом с демоном.
// Numbers are placeholders until balance (TZ: balance comes last). Pattern: whirl.
this.demon_clan09_meat_grinder <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.clan.09.meat_grinder",
		Name = "Мясорубка",
		Description = "Мясорубка (клановая способность).",
		Pattern = "whirl",
		DmgMin = 10,
		DmgMax = 14,
		Cost = 5,
		Fatigue = 12,
		MinRange = 1,
		MaxRange = 1
	}
});
