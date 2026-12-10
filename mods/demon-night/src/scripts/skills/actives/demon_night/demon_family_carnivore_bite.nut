// Demon Night family attack (carnivore, stage I): Разрывающий укус. Pattern: single; damage 12-18; cost 4 AP; range 1-1.
this.demon_family_carnivore_bite <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.attack.carnivore.bite",
		Name = "Разрывающий укус",
		Description = "Разрывающий укус (плотоядные, I уровень).",
		Pattern = "single",
		DmgMin = 12,
		DmgMax = 18,
		Cost = 4,
		Fatigue = 10,
		MinRange = 1,
		MaxRange = 1
	}
});
