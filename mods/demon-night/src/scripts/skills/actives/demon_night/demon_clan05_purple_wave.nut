// Demon Night clan ability (TZ 3, stage I). Волна по всем врагам рядом.
// Pattern: whirl. Numbers are placeholders until balance.
this.demon_clan05_purple_wave <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.clan.05.purple_wave",
		Name = "Пурпурная волна",
		Description = "Пурпурная волна (клановая способность).",
		Pattern = "whirl",
		DmgMin = 10,
		DmgMax = 14,
		Cost = 5,
		Fatigue = 12,
		MinRange = 1,
		MaxRange = 1
	}
});
