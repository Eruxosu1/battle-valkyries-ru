// Demon Night clan ability (TZ 3, stage I). Рывок к цели на 2-4 клетки и удар.
// Numbers are placeholders until balance (TZ: balance comes last). Pattern: pounce.
this.demon_clan01_hunt_dash <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.clan.01.hunt_dash",
		Name = "Охотничий рывок",
		Description = "Охотничий рывок (клановая способность).",
		Pattern = "pounce",
		DmgMin = 14,
		DmgMax = 20,
		Cost = 5,
		Fatigue = 12,
		MinRange = 2,
		MaxRange = 4
	}
});
