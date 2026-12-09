// Demon Night stage III (evolved) clan ability (TZ 4): evolved version of Споры кошмара.
// New trajectory/zone: pattern line (stage I was twin), 2 hits, reach 3. Numbers are placeholders until balance.
this.demon_clan13_nightmare_spores_iii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.clan.13.nightmare_spores_iii",
		Name = "Споры кошмара (эволюционный)",
		Description = "Споры кошмара, эволюционная форма (III уровень).",
		Pattern = "line",
		Hits = 2,
		Reach = 3,
		DmgMin = 12,
		DmgMax = 17,
		Cost = 6,
		Fatigue = 14,
		MinRange = 2,
		MaxRange = 3
	}
});
