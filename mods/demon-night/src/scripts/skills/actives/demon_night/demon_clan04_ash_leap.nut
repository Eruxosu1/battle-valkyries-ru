// Demon Night clan ability (TZ 3, stage I). Быстрый скачок к цели на 2-4 клетки.
// Pattern: pounce. Numbers are placeholders until balance.
this.demon_clan04_ash_leap <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.clan.04.ash_leap",
		Name = "Пепельный скачок",
		Description = "Пепельный скачок (клановая способность).",
		Pattern = "pounce",
		DmgMin = 14,
		DmgMax = 20,
		Cost = 5,
		Fatigue = 12,
		MinRange = 2,
		MaxRange = 4
	}
});
