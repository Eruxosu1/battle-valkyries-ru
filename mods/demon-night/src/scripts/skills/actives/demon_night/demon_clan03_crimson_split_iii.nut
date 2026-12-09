// Demon Night stage III (evolved) clan ability (TZ 4): evolved version of Багровый разлом крови.
// New trajectory/zone: pattern line (stage I was single), 3 hits, reach 2. Numbers are placeholders until balance.
this.demon_clan03_crimson_split_iii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.clan.03.crimson_split_iii",
		Name = "Багровый разлом крови (эволюционный)",
		Description = "Багровый разлом крови, эволюционная форма (III уровень).",
		Pattern = "line",
		Hits = 3,
		Reach = 2,
		DmgMin = 22,
		DmgMax = 31,
		Cost = 7,
		Fatigue = 16,
		MinRange = 1,
		MaxRange = 1
	}
});
