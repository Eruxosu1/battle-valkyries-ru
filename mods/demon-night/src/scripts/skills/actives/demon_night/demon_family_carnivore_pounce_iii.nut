// Demon Night stage III (evolved) family attack (TZ 4, Плотоядные). Прыжок к цели и три удара при приземлении.
// New sequence and a changed zone or trajectory: pattern pounce. Numbers are placeholders until balance.
this.demon_family_carnivore_pounce_iii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.attack.carnivore.pounce_iii",
		Name = "Хищный прыжок (эволюционный)",
		Description = "Хищный прыжок, эволюционная форма (III уровень).",
		Pattern = "pounce",
		Hits = 3,
		Reach = 2,
		DmgMin = 16,
		DmgMax = 22,
		Cost = 7,
		Fatigue = 16,
		MinRange = 2,
		MaxRange = 4
	}
});
