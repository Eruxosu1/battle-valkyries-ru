// Demon Night stage II version (TZ 4, Плотоядные). Прыжок на 2–4 клетки и два удара.
// Stage II = awakened (TZ 4): more hits (mechanic), own damage and cost. Numbers are placeholders until balance.
this.demon_family_carnivore_pounce_ii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.attack.carnivore.pounce_ii",
		Name = "Хищный прыжок (пробуждённый)",
		Description = "Хищный прыжок, пробуждённая форма: больше ударов (II уровень).",
		Pattern = "pounce",
		Hits = 2,
		DmgMin = 14,
		DmgMax = 20,
		Cost = 6,
		Fatigue = 14,
		MinRange = 2,
		MaxRange = 4
	}
});
