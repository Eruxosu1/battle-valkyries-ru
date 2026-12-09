// Demon Night stage III (evolved) family attack (TZ 4): evolved version of Цветочная ловушка.
// New trajectory/zone: pattern line (stage I was single), 3 hits, reach 2. Numbers are placeholders until balance.
this.demon_family_florid_bloom_trap_iii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.attack.florid.bloom_trap_iii",
		Name = "Цветочная ловушка (эволюционный)",
		Description = "Цветочная ловушка, эволюционная форма (III уровень).",
		Pattern = "line",
		Hits = 3,
		Reach = 2,
		DmgMin = 14,
		DmgMax = 22,
		Cost = 6,
		Fatigue = 14,
		MinRange = 1,
		MaxRange = 1
	}
});
