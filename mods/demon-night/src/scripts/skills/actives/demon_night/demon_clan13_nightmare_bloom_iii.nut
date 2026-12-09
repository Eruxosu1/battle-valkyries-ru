// Demon Night stage III (evolved) clan ability (TZ 4): evolved version of Ядовитое цветение кошмара.
// New trajectory/zone: pattern whirl (stage I was whirl), 3 hits, reach 2. Numbers are placeholders until balance.
this.demon_clan13_nightmare_bloom_iii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.clan.13.nightmare_bloom_iii",
		Name = "Ядовитое цветение кошмара (эволюционный)",
		Description = "Ядовитое цветение кошмара, эволюционная форма (III уровень).",
		Pattern = "whirl",
		Hits = 3,
		Reach = 2,
		DmgMin = 14,
		DmgMax = 19,
		Cost = 6,
		Fatigue = 14,
		MinRange = 1,
		MaxRange = 1
	}
});
