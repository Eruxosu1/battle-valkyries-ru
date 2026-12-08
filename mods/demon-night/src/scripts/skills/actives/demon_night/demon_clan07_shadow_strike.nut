// Demon Night clan ability (TZ 3, stage I). Удар из тени (условие невидимости пока не реализовано).
// Numbers are placeholders until balance (TZ: balance comes last). Pattern: single.
this.demon_clan07_shadow_strike <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.clan.07.shadow_strike",
		Name = "Удар из сумрака",
		Description = "Удар из сумрака (клановая способность).",
		Pattern = "single",
		DmgMin = 16,
		DmgMax = 24,
		Cost = 4,
		Fatigue = 10,
		MinRange = 1,
		MaxRange = 1
	}
});
