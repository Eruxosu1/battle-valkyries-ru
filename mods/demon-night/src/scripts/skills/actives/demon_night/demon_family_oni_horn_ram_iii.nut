// Demon Night stage III (evolved) family attack (TZ 4): evolved version of Таран рогами.
// New trajectory/zone: pattern pounce (stage I was pounce), 3 hits, reach 3. Numbers are placeholders until balance.
this.demon_family_oni_horn_ram_iii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.attack.oni.horn_ram_iii",
		Name = "Таран рогами (эволюционный)",
		Description = "Таран рогами, эволюционная форма (III уровень).",
		Pattern = "pounce",
		Hits = 3,
		Reach = 3,
		DmgMin = 17,
		DmgMax = 24,
		Cost = 6,
		Fatigue = 14,
		MinRange = 2,
		MaxRange = 3
	}
});
