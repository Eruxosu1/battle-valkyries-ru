// Demon Night stage III (evolved) family attack (TZ 4, Плотоядные). Перекрёстные рассечения по линии через цель.
// New sequence and a changed zone or trajectory: pattern line. Numbers are placeholders until balance.
this.demon_family_carnivore_twin_claw_iii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.attack.carnivore.twin_claw_iii",
		Name = "Рассечение двумя когтями (эволюционный)",
		Description = "Рассечение двумя когтями, эволюционная форма (III уровень).",
		Pattern = "line",
		Hits = 2,
		Reach = 2,
		DmgMin = 12,
		DmgMax = 16,
		Cost = 7,
		Fatigue = 16,
		MinRange = 1,
		MaxRange = 1
	}
});
