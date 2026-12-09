// Demon Night stage III (evolved) family attack (TZ 4): evolved version of Выстрел наростом.
// New trajectory/zone: pattern line (stage I was single), 3 hits, reach 4. Numbers are placeholders until balance.
this.demon_family_grotesque_growth_shot_iii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.attack.grotesque.growth_shot_iii",
		Name = "Выстрел наростом (эволюционный)",
		Description = "Выстрел наростом, эволюционная форма (III уровень).",
		Pattern = "line",
		Hits = 3,
		Reach = 4,
		DmgMin = 17,
		DmgMax = 24,
		Cost = 5,
		Fatigue = 12,
		MinRange = 2,
		MaxRange = 4
	}
});
