// Demon Night stage III (evolved) family attack (TZ 4, Плотоядные). Укус по цели и всем соседям цели (зона вокруг цели).
// New sequence and a changed zone or trajectory: pattern zone. Numbers are placeholders until balance.
this.demon_family_carnivore_bite_iii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.attack.carnivore.bite_iii",
		Name = "Разрывающий укус (эволюционный)",
		Description = "Разрывающий укус, эволюционная форма (III уровень).",
		Pattern = "zone",
		Hits = 2,
		Reach = 2,
		DmgMin = 14,
		DmgMax = 20,
		Cost = 6,
		Fatigue = 14,
		MinRange = 1,
		MaxRange = 1
	}
});
