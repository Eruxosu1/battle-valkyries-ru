// Demon Night stage III (evolved) clan ability (TZ 4): evolved version of Пепельный скачок.
// New trajectory/zone: pattern pounce (stage I was pounce), 3 hits, reach 4. Numbers are placeholders until balance.
this.demon_clan04_ash_leap_iii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.clan.04.ash_leap_iii",
		Name = "Пепельный скачок (эволюционный)",
		Description = "Пепельный скачок, эволюционная форма (III уровень).",
		Pattern = "pounce",
		Hits = 3,
		Reach = 4,
		DmgMin = 17,
		DmgMax = 24,
		Cost = 6,
		Fatigue = 14,
		MinRange = 2,
		MaxRange = 4
	}
});
