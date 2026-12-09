// Demon Night clan ability (TZ 3, stage I). Клан 06. Захват щупальцем на 1-2 клетки.
// Pattern: single. Numbers are placeholders until balance.
this.demon_clan06_tentacle_grip <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.clan.06.tentacle_grip",
		Name = "Щупальцевый захват",
		Description = "Щупальцевый захват (клановая способность).",
		Pattern = "single",
		DmgMin = 12,
		DmgMax = 18,
		Cost = 4,
		Fatigue = 10,
		MinRange = 1,
		MaxRange = 2
	}
});
