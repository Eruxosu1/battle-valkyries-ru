// Demon Night stage III (evolved) family attack (TZ 4): evolved version of Пасть бездны.
// New trajectory/zone: pattern line (stage I was single), 3 hits, reach 2. Numbers are placeholders until balance.
this.demon_family_ocular_maw_abyss_iii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.attack.ocular.maw_abyss_iii",
		Name = "Пасть бездны (эволюционный)",
		Description = "Пасть бездны, эволюционная форма (III уровень).",
		Pattern = "line",
		Hits = 3,
		Reach = 2,
		DmgMin = 19,
		DmgMax = 26,
		Cost = 6,
		Fatigue = 14,
		MinRange = 1,
		MaxRange = 2
	}
});
