// Demon Night clan ability (TZ 3, stage I). Клан 14. Поле вокруг демона: удар по соседям.
// Pattern: whirl. Numbers are placeholders until balance.
this.demon_clan14_bottomless_field <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.clan.14.bottomless_field",
		Name = "Бездонное поле",
		Description = "Бездонное поле (клановая способность).",
		Pattern = "whirl",
		DmgMin = 10,
		DmgMax = 14,
		Cost = 5,
		Fatigue = 12,
		MinRange = 1,
		MaxRange = 1
	}
});
