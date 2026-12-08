// Demon Night family attack (carnivore, stage I): Раздирающий вихрь. Pattern: whirl; damage 10-14; cost 5 AP; range 1-1.
this.demon_family_carnivore_whirl <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.attack.carnivore.whirl",
		Name = "Раздирающий вихрь",
		Description = "Раздирающий вихрь (плотоядные, I уровень).",
		Pattern = "whirl",
		DmgMin = 10,
		DmgMax = 14,
		Cost = 5,
		Fatigue = demon_family_carnivore_whirl0,
		MinRange = 1,
		MaxRange = 1
	}
});
