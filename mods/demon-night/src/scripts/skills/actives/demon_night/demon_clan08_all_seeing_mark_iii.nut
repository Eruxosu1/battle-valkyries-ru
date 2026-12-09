// Demon Night stage III (evolved) clan ability (TZ 4): evolved version of Всевидящая метка.
// New trajectory/zone: pattern line (stage I was single), 3 hits, reach 4. Numbers are placeholders until balance.
this.demon_clan08_all_seeing_mark_iii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.clan.08.all_seeing_mark_iii",
		Name = "Всевидящая метка (эволюционный)",
		Description = "Всевидящая метка, эволюционная форма (III уровень).",
		Pattern = "line",
		Hits = 3,
		Reach = 4,
		DmgMin = 12,
		DmgMax = 19,
		Cost = 4,
		Fatigue = 10,
		MinRange = 2,
		MaxRange = 4
	}
});
