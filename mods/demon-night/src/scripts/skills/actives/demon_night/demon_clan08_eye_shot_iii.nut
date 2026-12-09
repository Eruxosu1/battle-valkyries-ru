// Demon Night stage III (evolved) clan ability (TZ 4): evolved version of Глазной выстрел.
// New trajectory/zone: pattern line (stage I was single), 3 hits, reach 4. Numbers are placeholders until balance.
this.demon_clan08_eye_shot_iii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.clan.08.eye_shot_iii",
		Name = "Глазной выстрел (эволюционный)",
		Description = "Глазной выстрел, эволюционная форма (III уровень).",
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
