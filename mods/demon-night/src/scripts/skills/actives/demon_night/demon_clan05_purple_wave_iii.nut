// Demon Night stage III (evolved) clan ability (TZ 4): evolved version of Пурпурная волна.
// New trajectory/zone: pattern whirl (stage I was whirl), 3 hits, reach 2. Numbers are placeholders until balance.
this.demon_clan05_purple_wave_iii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.clan.05.purple_wave_iii",
		Name = "Пурпурная волна (эволюционный)",
		Description = "Пурпурная волна, эволюционная форма (III уровень).",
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
