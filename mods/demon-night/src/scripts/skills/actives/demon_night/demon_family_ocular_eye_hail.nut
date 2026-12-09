// Demon Night family attack (Окоморфы, stage I). Залп глаз по клеткам (два снаряда в модели).
// Pattern: twin. Numbers are placeholders until balance (TZ: balance comes last).
this.demon_family_ocular_eye_hail <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.attack.ocular.eye_hail",
		Name = "Град глаз",
		Description = "Град глаз (Окоморфы, I уровень).",
		Pattern = "twin",
		DmgMin = 10,
		DmgMax = 14,
		Cost = 5,
		Fatigue = 12,
		MinRange = 2,
		MaxRange = 4
	}
});
