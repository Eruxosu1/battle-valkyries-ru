// Demon Night stage III (evolved) clan ability (TZ 4): evolved version of Тысяча взглядов.
// New trajectory/zone: pattern line (stage I was twin), 2 hits, reach 4. Numbers are placeholders until balance.
this.demon_clan10_thousand_gazes_iii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.clan.10.thousand_gazes_iii",
		Name = "Тысяча взглядов (эволюционный)",
		Description = "Тысяча взглядов, эволюционная форма (III уровень).",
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
