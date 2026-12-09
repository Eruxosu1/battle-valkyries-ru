// Demon Night stage III (evolved) family attack (TZ 4): evolved version of Ядовитое цветение.
// New trajectory/zone: pattern whirl (stage I was whirl), 3 hits, reach 2. Numbers are placeholders until balance.
this.demon_family_florid_poison_bloom_iii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.attack.florid.poison_bloom_iii",
		Name = "Ядовитое цветение (эволюционный)",
		Description = "Ядовитое цветение, эволюционная форма (III уровень).",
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
