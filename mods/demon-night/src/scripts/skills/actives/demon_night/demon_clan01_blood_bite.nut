// Demon Night clan ability (TZ 3, stage I). Укус с кровотечением (эффект пока не реализован).
// Numbers are placeholders until balance (TZ: balance comes last). Pattern: single.
this.demon_clan01_blood_bite <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.clan.01.blood_bite",
		Name = "Кровавый укус",
		Description = "Кровавый укус (клановая способность).",
		Pattern = "single",
		DmgMin = 12,
		DmgMax = 18,
		Cost = 4,
		Fatigue = 10,
		MinRange = 1,
		MaxRange = 1
	}
});
