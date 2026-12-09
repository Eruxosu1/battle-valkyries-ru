// Demon Night stage III (evolved) family attack (TZ 4, Плотоядные). Три разреза вдоль линии через цель (траектория).
// New sequence and a changed zone or trajectory: pattern line. Numbers are placeholders until balance.
this.demon_family_carnivore_claw_cut_iii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.attack.carnivore.claw_cut_iii",
		Name = "Когтистый разрез (эволюционный)",
		Description = "Когтистый разрез, эволюционная форма (III уровень).",
		Pattern = "line",
		Hits = 3,
		Reach = 2,
		DmgMin = 16,
		DmgMax = 24,
		Cost = 6,
		Fatigue = 14,
		MinRange = 1,
		MaxRange = 1
	}
});
