// Demon Night stage II clan ability (TZ 4, Флориды). Клан 12. Два захвата корнями.
// Awakened form: more hits, own damage. Numbers are placeholders until balance.
this.demon_clan12_root_seize_ii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.clan.12.root_seize_ii",
		Name = "Корневой захват (пробуждённый)",
		Description = "Корневой захват, пробуждённая форма (II уровень).",
		Pattern = "single",
		Hits = 2,
		DmgMin = 12,
		DmgMax = 18,
		Cost = 4,
		Fatigue = 10,
		MinRange = 1,
		MaxRange = 2
	}
});
