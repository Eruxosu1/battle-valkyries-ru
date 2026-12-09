// Demon Night family attack (Окоморфы, stage I). Укус раскрывшейся пасти, досягаемость 2.
// Pattern: single. Numbers are placeholders until balance (TZ: balance comes last).
this.demon_family_ocular_maw_abyss <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.attack.ocular.maw_abyss",
		Name = "Пасть бездны",
		Description = "Пасть бездны (Окоморфы, I уровень).",
		Pattern = "single",
		DmgMin = 16,
		DmgMax = 22,
		Cost = 5,
		Fatigue = 12,
		MinRange = 1,
		MaxRange = 2
	}
});
