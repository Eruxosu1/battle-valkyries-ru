// Demon Night family attack (carnivore, stage I): Когтистый разрез. Pattern: single; damage 14-22; cost 4 AP; range 1-1.
this.demon_family_carnivore_claw_cut <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.attack.carnivore.claw_cut",
		Name = "Когтистый разрез",
		Description = "Когтистый разрез (плотоядные, I уровень).",
		Pattern = "single",
		DmgMin = 14,
		DmgMax = 22,
		Cost = 4,
		Fatigue = demon_family_carnivore_claw_cut0,
		MinRange = 1,
		MaxRange = 1
	}
});
