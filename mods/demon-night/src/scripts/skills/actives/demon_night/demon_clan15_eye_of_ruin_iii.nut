// Demon Night stage III (evolved) clan ability (TZ 4): evolved version of Око разрушения.
// New trajectory/zone: pattern line (stage I was single), 3 hits, reach 4. Numbers are placeholders until balance.
this.demon_clan15_eye_of_ruin_iii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.clan.15.eye_of_ruin_iii",
		Name = "Око разрушения (эволюционный)",
		Description = "Око разрушения, эволюционная форма (III уровень).",
		Pattern = "line",
		Hits = 3,
		Reach = 4,
		DmgMin = 22,
		DmgMax = 29,
		Cost = 7,
		Fatigue = 16,
		MinRange = 2,
		MaxRange = 4
	}
});
