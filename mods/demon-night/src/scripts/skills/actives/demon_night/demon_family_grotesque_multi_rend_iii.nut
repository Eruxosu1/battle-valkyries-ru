// Demon Night stage III (evolved) family attack (TZ 4): evolved version of Многорукий разрыв.
// New trajectory/zone: pattern line (stage I was twin), 2 hits, reach 2. Numbers are placeholders until balance.
this.demon_family_grotesque_multi_rend_iii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.attack.grotesque.multi_rend_iii",
		Name = "Многорукий разрыв (эволюционный)",
		Description = "Многорукий разрыв, эволюционная форма (III уровень).",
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
