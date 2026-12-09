// Demon Night stage III (evolved) family attack (TZ 4): evolved version of Хлыст лианы.
// New trajectory/zone: pattern line (stage I was single), 3 hits, reach 2. Numbers are placeholders until balance.
this.demon_family_florid_vine_whip_iii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.attack.florid.vine_whip_iii",
		Name = "Хлыст лианы (эволюционный)",
		Description = "Хлыст лианы, эволюционная форма (III уровень).",
		Pattern = "line",
		Hits = 3,
		Reach = 2,
		DmgMin = 12,
		DmgMax = 19,
		Cost = 5,
		Fatigue = 12,
		MinRange = 1,
		MaxRange = 2
	}
});
