// Demon Night stage III (evolved) family attack (TZ 4): evolved version of Глазное копьё.
// New trajectory/zone: pattern line (stage I was single), 3 hits, reach 4. Numbers are placeholders until balance.
this.demon_family_ocular_eye_lance_iii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.attack.ocular.eye_lance_iii",
		Name = "Глазное копьё (эволюционный)",
		Description = "Глазное копьё, эволюционная форма (III уровень).",
		Pattern = "line",
		Hits = 3,
		Reach = 4,
		DmgMin = 17,
		DmgMax = 24,
		Cost = 5,
		Fatigue = 12,
		MinRange = 2,
		MaxRange = 4
	}
});
