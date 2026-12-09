// Demon Night stage III (evolved) family attack (TZ 4): evolved version of Сокрушающий кулак.
// New trajectory/zone: pattern line (stage I was single), 3 hits, reach 2. Numbers are placeholders until balance.
this.demon_family_oni_crushing_fist_iii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.attack.oni.crushing_fist_iii",
		Name = "Сокрушающий кулак (эволюционный)",
		Description = "Сокрушающий кулак, эволюционная форма (III уровень).",
		Pattern = "line",
		Hits = 3,
		Reach = 2,
		DmgMin = 17,
		DmgMax = 26,
		Cost = 6,
		Fatigue = 14,
		MinRange = 1,
		MaxRange = 1
	}
});
