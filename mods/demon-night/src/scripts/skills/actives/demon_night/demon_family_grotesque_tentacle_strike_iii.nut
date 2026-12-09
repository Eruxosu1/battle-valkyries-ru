// Demon Night stage III (evolved) family attack (TZ 4): evolved version of Щупальцевый удар.
// New trajectory/zone: pattern line (stage I was single), 3 hits, reach 2. Numbers are placeholders until balance.
this.demon_family_grotesque_tentacle_strike_iii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.attack.grotesque.tentacle_strike_iii",
		Name = "Щупальцевый удар (эволюционный)",
		Description = "Щупальцевый удар, эволюционная форма (III уровень).",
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
