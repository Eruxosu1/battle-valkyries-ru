// Demon Night stage III (evolved) family attack (TZ 4): evolved version of Размашистый удар.
// New trajectory/zone: pattern whirl (stage I was whirl), 3 hits, reach 2. Numbers are placeholders until balance.
this.demon_family_oni_wide_swing_iii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.attack.oni.wide_swing_iii",
		Name = "Размашистый удар (эволюционный)",
		Description = "Размашистый удар, эволюционная форма (III уровень).",
		Pattern = "whirl",
		Hits = 3,
		Reach = 2,
		DmgMin = 12,
		DmgMax = 17,
		Cost = 6,
		Fatigue = 14,
		MinRange = 1,
		MaxRange = 1
	}
});
