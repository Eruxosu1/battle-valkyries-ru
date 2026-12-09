// Demon Night stage II family attack (TZ 4, Они). Таран и второй удар рогами.
// Awakened form: more hits, own damage. Numbers are placeholders until balance.
this.demon_family_oni_horn_ram_ii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.attack.oni.horn_ram_ii",
		Name = "Таран рогами (пробуждённый)",
		Description = "Таран рогами, пробуждённая форма (II уровень).",
		Pattern = "pounce",
		Hits = 2,
		DmgMin = 14,
		DmgMax = 20,
		Cost = 5,
		Fatigue = 12,
		MinRange = 2,
		MaxRange = 3
	}
});
