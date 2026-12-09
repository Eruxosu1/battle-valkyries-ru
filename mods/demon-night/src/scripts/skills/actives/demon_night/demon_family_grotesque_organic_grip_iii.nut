// Demon Night stage III (evolved) family attack (TZ 4): evolved version of Органический захват.
// New trajectory/zone: pattern line (stage I was single), 3 hits, reach 2. Numbers are placeholders until balance.
this.demon_family_grotesque_organic_grip_iii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.attack.grotesque.organic_grip_iii",
		Name = "Органический захват (эволюционный)",
		Description = "Органический захват, эволюционная форма (III уровень).",
		Pattern = "line",
		Hits = 3,
		Reach = 2,
		DmgMin = 17,
		DmgMax = 24,
		Cost = 6,
		Fatigue = 14,
		MinRange = 1,
		MaxRange = 1
	}
});
