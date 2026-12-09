// Demon Night stage III (evolved) clan ability (TZ 4): evolved version of Пожирающий бросок.
// New trajectory/zone: pattern pounce (stage I was pounce), 3 hits, reach 3. Numbers are placeholders until balance.
this.demon_clan11_devouring_hurl_iii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.clan.11.devouring_hurl_iii",
		Name = "Пожирающий бросок (эволюционный)",
		Description = "Пожирающий бросок, эволюционная форма (III уровень).",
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
