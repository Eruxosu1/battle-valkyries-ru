// Demon Night family attack (carnivore, stage I): Рассечение двумя когтями. Pattern: twin; damage 10-14; cost 5 AP; range 1-1.
this.demon_family_carnivore_twin_claw <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.attack.carnivore.twin_claw",
		Name = "Рассечение двумя когтями",
		Description = "Рассечение двумя когтями (плотоядные, I уровень).",
		Pattern = "twin",
		DmgMin = 10,
		DmgMax = 14,
		Cost = 5,
		Fatigue = demon_family_carnivore_twin_claw0,
		MinRange = 1,
		MaxRange = 1
	}
});
