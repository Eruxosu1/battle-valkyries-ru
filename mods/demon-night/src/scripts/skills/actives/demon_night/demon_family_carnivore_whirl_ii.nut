// Demon Night stage II version (TZ 4, Плотоядные). Два круга по соседним врагам.
// Stage II = awakened (TZ 4): more hits (mechanic), own damage and cost. Numbers are placeholders until balance.
this.demon_family_carnivore_whirl_ii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.attack.carnivore.whirl_ii",
		Name = "Раздирающий вихрь (пробуждённый)",
		Description = "Раздирающий вихрь, пробуждённая форма: больше ударов (II уровень).",
		Pattern = "whirl",
		Hits = 2,
		DmgMin = 10,
		DmgMax = 14,
		Cost = 6,
		Fatigue = 14,
		MinRange = 1,
		MaxRange = 1
	}
});
