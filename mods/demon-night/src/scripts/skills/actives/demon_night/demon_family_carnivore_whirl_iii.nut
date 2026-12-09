// Demon Night stage III (evolved) family attack (TZ 4, Плотоядные). Три круга по соседним врагам.
// New sequence and a changed zone or trajectory: pattern whirl. Numbers are placeholders until balance.
this.demon_family_carnivore_whirl_iii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.attack.carnivore.whirl_iii",
		Name = "Раздирающий вихрь (эволюционный)",
		Description = "Раздирающий вихрь, эволюционная форма (III уровень).",
		Pattern = "whirl",
		Hits = 3,
		Reach = 2,
		DmgMin = 12,
		DmgMax = 16,
		Cost = 7,
		Fatigue = 16,
		MinRange = 1,
		MaxRange = 1
	}
});
