// Demon Night stage II version (TZ 4, Плотоядные). Три удара когтями по цели.
// Stage II = awakened (TZ 4): more hits (mechanic), own damage and cost. Numbers are placeholders until balance.
this.demon_family_carnivore_twin_claw_ii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.attack.carnivore.twin_claw_ii",
		Name = "Рассечение двумя когтями (пробуждённый)",
		Description = "Рассечение двумя когтями, пробуждённая форма: больше ударов (II уровень).",
		Pattern = "twin",
		Hits = 3,
		DmgMin = 10,
		DmgMax = 14,
		Cost = 6,
		Fatigue = 14,
		MinRange = 1,
		MaxRange = 1
	}
});
