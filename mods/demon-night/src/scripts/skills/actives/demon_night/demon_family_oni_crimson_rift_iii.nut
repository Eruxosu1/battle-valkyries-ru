// Demon Night stage III (evolved) family attack (TZ 4): evolved version of Багровый разлом.
// New trajectory/zone: pattern line (stage I was single), 3 hits, reach 2. Numbers are placeholders until balance.
this.demon_family_oni_crimson_rift_iii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.attack.oni.crimson_rift_iii",
		Name = "Багровый разлом (эволюционный)",
		Description = "Багровый разлом, эволюционная форма (III уровень).",
		Pattern = "line",
		Hits = 3,
		Reach = 2,
		DmgMin = 22,
		DmgMax = 31,
		Cost = 7,
		Fatigue = 16,
		MinRange = 1,
		MaxRange = 1
	}
});
