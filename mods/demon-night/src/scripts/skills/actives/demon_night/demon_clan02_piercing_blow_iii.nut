// Demon Night stage III (evolved) clan ability (TZ 4): evolved version of Пробивной удар.
// New trajectory/zone: pattern line (stage I was single), 3 hits, reach 2. Numbers are placeholders until balance.
this.demon_clan02_piercing_blow_iii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.clan.02.piercing_blow_iii",
		Name = "Пробивной удар (эволюционный)",
		Description = "Пробивной удар, эволюционная форма (III уровень).",
		Pattern = "line",
		Hits = 3,
		Reach = 2,
		DmgMin = 22,
		DmgMax = 29,
		Cost = 6,
		Fatigue = 14,
		MinRange = 1,
		MaxRange = 1
	}
});
