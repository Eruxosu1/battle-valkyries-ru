// Demon Night stage III (evolved) clan ability (TZ 4): evolved version of Щупальцевый захват.
// New trajectory/zone: pattern line (stage I was single), 3 hits, reach 2. Numbers are placeholders until balance.
this.demon_clan06_tentacle_grip_iii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.clan.06.tentacle_grip_iii",
		Name = "Щупальцевый захват (эволюционный)",
		Description = "Щупальцевый захват, эволюционная форма (III уровень).",
		Pattern = "line",
		Hits = 3,
		Reach = 2,
		DmgMin = 14,
		DmgMax = 22,
		Cost = 5,
		Fatigue = 12,
		MinRange = 1,
		MaxRange = 2
	}
});
