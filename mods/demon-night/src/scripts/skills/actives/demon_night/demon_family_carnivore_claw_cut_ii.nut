// Demon Night stage II version (TZ 4, Плотоядные). Два разреза подряд.
// Stage II = awakened (TZ 4): more hits (mechanic), own damage and cost. Numbers are placeholders until balance.
this.demon_family_carnivore_claw_cut_ii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.attack.carnivore.claw_cut_ii",
		Name = "Когтистый разрез (пробуждённый)",
		Description = "Когтистый разрез, пробуждённая форма: больше ударов (II уровень).",
		Pattern = "single",
		Hits = 2,
		DmgMin = 14,
		DmgMax = 22,
		Cost = 5,
		Fatigue = 12,
		MinRange = 1,
		MaxRange = 1
	}
});
