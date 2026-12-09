// Demon Night stage II clan ability (TZ 4, Флориды). Клан 12. Два удара с восстановлением здоровья.
// Awakened form: more hits, own damage. Numbers are placeholders until balance.
this.demon_clan12_bloom_restore_ii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.clan.12.bloom_restore_ii",
		Name = "Цветочное восстановление (пробуждённый)",
		Description = "Цветочное восстановление, пробуждённая форма (II уровень).",
		Pattern = "single",
		Hits = 2,
		DmgMin = 10,
		DmgMax = 14,
		Cost = 4,
		Fatigue = 10,
		MinRange = 1,
		MaxRange = 1
	}
});
