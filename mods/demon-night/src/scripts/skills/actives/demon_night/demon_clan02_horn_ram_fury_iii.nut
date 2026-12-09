// Demon Night stage III (evolved) clan ability (TZ 4): evolved version of Таран рогами ярости.
// New trajectory/zone: pattern pounce (stage I was pounce), 3 hits, reach 3. Numbers are placeholders until balance.
this.demon_clan02_horn_ram_fury_iii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.clan.02.horn_ram_fury_iii",
		Name = "Таран рогами ярости (эволюционный)",
		Description = "Таран рогами ярости, эволюционная форма (III уровень).",
		Pattern = "pounce",
		Hits = 3,
		Reach = 3,
		DmgMin = 19,
		DmgMax = 26,
		Cost = 6,
		Fatigue = 14,
		MinRange = 2,
		MaxRange = 3
	}
});
