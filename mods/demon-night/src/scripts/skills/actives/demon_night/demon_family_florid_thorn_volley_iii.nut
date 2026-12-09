// Demon Night stage III (evolved) family attack (TZ 4): evolved version of Шипастый залп.
// New trajectory/zone: pattern line (stage I was twin), 2 hits, reach 4. Numbers are placeholders until balance.
this.demon_family_florid_thorn_volley_iii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.attack.florid.thorn_volley_iii",
		Name = "Шипастый залп (эволюционный)",
		Description = "Шипастый залп, эволюционная форма (III уровень).",
		Pattern = "line",
		Hits = 2,
		Reach = 4,
		DmgMin = 12,
		DmgMax = 17,
		Cost = 6,
		Fatigue = 14,
		MinRange = 2,
		MaxRange = 4
	}
});
