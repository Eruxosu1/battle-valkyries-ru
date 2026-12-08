// Demon Night family attack (carnivore, stage I): Хищный прыжок. Pattern: pounce; damage 14-20; cost 5 AP; range 2-3.
this.demon_family_carnivore_pounce <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.attack.carnivore.pounce",
		Name = "Хищный прыжок",
		Description = "Хищный прыжок (плотоядные, I уровень).",
		Pattern = "pounce",
		DmgMin = 14,
		DmgMax = 20,
		Cost = 5,
		Fatigue = demon_family_carnivore_pounce0,
		MinRange = 2,
		MaxRange = 3
	}
});
