// Demon Night stage III (evolved) clan ability (TZ 4): evolved version of Бездонное поле.
// New trajectory/zone: pattern whirl (stage I was whirl), 3 hits, reach 2. Numbers are placeholders until balance.
this.demon_clan14_bottomless_field_iii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.clan.14.bottomless_field_iii",
		Name = "Бездонное поле (эволюционный)",
		Description = "Бездонное поле, эволюционная форма (III уровень).",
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
