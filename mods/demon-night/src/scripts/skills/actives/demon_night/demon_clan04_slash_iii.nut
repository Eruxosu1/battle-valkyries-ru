// Demon Night stage III (evolved) clan ability (TZ 4): evolved version of Рассечение.
// New trajectory/zone: pattern line (stage I was single), 3 hits, reach 2. Numbers are placeholders until balance.
this.demon_clan04_slash_iii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.clan.04.slash_iii",
		Name = "Рассечение (эволюционный)",
		Description = "Рассечение, эволюционная форма (III уровень).",
		Pattern = "line",
		Hits = 3,
		Reach = 2,
		DmgMin = 17,
		DmgMax = 24,
		Cost = 5,
		Fatigue = 12,
		MinRange = 1,
		MaxRange = 1
	}
});
