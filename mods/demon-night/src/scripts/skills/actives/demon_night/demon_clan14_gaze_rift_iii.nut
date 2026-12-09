// Demon Night stage III (evolved) clan ability (TZ 4): evolved version of Глазастый разлом.
// New trajectory/zone: pattern line (stage I was single), 3 hits, reach 3. Numbers are placeholders until balance.
this.demon_clan14_gaze_rift_iii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.clan.14.gaze_rift_iii",
		Name = "Глазастый разлом (эволюционный)",
		Description = "Глазастый разлом, эволюционная форма (III уровень).",
		Pattern = "line",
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
