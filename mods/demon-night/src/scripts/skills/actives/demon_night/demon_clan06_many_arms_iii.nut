// Demon Night stage III (evolved) clan ability (TZ 4): evolved version of Многорукий удар.
// New trajectory/zone: pattern line (stage I was twin), 2 hits, reach 2. Numbers are placeholders until balance.
this.demon_clan06_many_arms_iii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.clan.06.many_arms_iii",
		Name = "Многорукий удар (эволюционный)",
		Description = "Многорукий удар, эволюционная форма (III уровень).",
		Pattern = "line",
		Hits = 2,
		Reach = 2,
		DmgMin = 12,
		DmgMax = 17,
		Cost = 6,
		Fatigue = 14,
		MinRange = 1,
		MaxRange = 1
	}
});
