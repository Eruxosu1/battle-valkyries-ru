// Demon Night family far attack (TZ 7, Они). Single target at distance 2-4. Numbers are placeholders until balance.
this.demon_family_oni_crimson_blow <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.attack.oni.crimson_blow",
		Name = "Багровый удар",
		Description = "Багровый удар (дальняя атака, I уровень).",
		Pattern = "single",
		DmgMin = 12,
		DmgMax = 18,
		Cost = 4,
		Fatigue = 10,
		MinRange = 2,
		MaxRange = 4
	}
});
