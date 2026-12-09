// Demon Night stage II family attack (TZ 4, Гротескные). Два щупальцевых удара с досягаемостью 2.
// Awakened form: more hits, own damage. Numbers are placeholders until balance.
this.demon_family_grotesque_tentacle_strike_ii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.attack.grotesque.tentacle_strike_ii",
		Name = "Щупальцевый удар (пробуждённый)",
		Description = "Щупальцевый удар, пробуждённая форма (II уровень).",
		Pattern = "single",
		Hits = 2,
		DmgMin = 12,
		DmgMax = 18,
		Cost = 4,
		Fatigue = 10,
		MinRange = 1,
		MaxRange = 2
	}
});
