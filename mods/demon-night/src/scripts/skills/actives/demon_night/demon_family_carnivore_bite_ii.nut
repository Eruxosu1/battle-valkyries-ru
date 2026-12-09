// Demon Night stage II version (TZ 4, Плотоядные). Два укуса подряд: челюсть не отпускает.
// Stage II = awakened (TZ 4): more hits (mechanic), own damage and cost. Numbers are placeholders until balance.
this.demon_family_carnivore_bite_ii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.attack.carnivore.bite_ii",
		Name = "Разрывающий укус (пробуждённый)",
		Description = "Разрывающий укус, пробуждённая форма: больше ударов (II уровень).",
		Pattern = "single",
		Hits = 2,
		DmgMin = 14,
		DmgMax = 20,
		Cost = 5,
		Fatigue = 12,
		MinRange = 1,
		MaxRange = 1
	}
});
