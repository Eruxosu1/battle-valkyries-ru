// Demon Night family attack (Окоморфы, stage I). Три выстрела подряд (два удара в модели).
// Pattern: twin. Numbers are placeholders until balance (TZ: balance comes last).
this.demon_family_ocular_multi_shot <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.attack.ocular.multi_shot",
		Name = "Множественный выстрел",
		Description = "Множественный выстрел (Окоморфы, I уровень).",
		Pattern = "twin",
		DmgMin = 10,
		DmgMax = 14,
		Cost = 5,
		Fatigue = 12,
		MinRange = 2,
		MaxRange = 4
	}
});
