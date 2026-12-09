// Demon Night stage III (evolved) clan ability (TZ 4): evolved version of Всевидящее проклятие.
// New trajectory/zone: pattern line (stage I was single), 3 hits, reach 4. Numbers are placeholders until balance.
this.demon_clan15_all_seeing_curse_iii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.clan.15.all_seeing_curse_iii",
		Name = "Всевидящее проклятие (эволюционный)",
		Description = "Всевидящее проклятие, эволюционная форма (III уровень).",
		Pattern = "line",
		Hits = 3,
		Reach = 4,
		DmgMin = 14,
		DmgMax = 22,
		Cost = 5,
		Fatigue = 12,
		MinRange = 2,
		MaxRange = 4
	}
});
