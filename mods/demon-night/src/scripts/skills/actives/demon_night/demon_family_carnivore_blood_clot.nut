// Demon Night family far attack (TZ 7, Плотоядные). Single target at distance 2-4. Numbers are placeholders until balance.
this.demon_family_carnivore_blood_clot <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.attack.carnivore.blood_clot",
		Name = "Кровавый сгусток",
		Description = "Кровавый сгусток (дальняя атака, I уровень).",
		Pattern = "single",
		DmgMin = 12,
		DmgMax = 18,
		Cost = 4,
		Fatigue = 10,
		MinRange = 2,
		MaxRange = 4
	}
});
