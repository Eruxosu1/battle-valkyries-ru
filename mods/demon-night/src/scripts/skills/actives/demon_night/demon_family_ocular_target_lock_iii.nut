// Demon Night stage III (evolved) family attack (TZ 4): evolved version of Слежение за целью.
// New trajectory/zone: pattern line (stage I was single), 3 hits, reach 4. Numbers are placeholders until balance.
this.demon_family_ocular_target_lock_iii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.attack.ocular.target_lock_iii",
		Name = "Слежение за целью (эволюционный)",
		Description = "Слежение за целью, эволюционная форма (III уровень).",
		Pattern = "line",
		Hits = 3,
		Reach = 4,
		DmgMin = 14,
		DmgMax = 22,
		Cost = 5,
		Fatigue = 12,
		MinRange = 1,
		MaxRange = 4
	}
});
