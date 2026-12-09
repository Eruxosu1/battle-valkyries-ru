// Demon Night stage II clan ability (TZ 4, Окоморфы). Клан 14. Два круга поля.
// Awakened form: more hits, own damage. Numbers are placeholders until balance.
this.demon_clan14_bottomless_field_ii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.clan.14.bottomless_field_ii",
		Name = "Бездонное поле (пробуждённый)",
		Description = "Бездонное поле, пробуждённая форма (II уровень).",
		Pattern = "whirl",
		Hits = 2,
		DmgMin = 10,
		DmgMax = 14,
		Cost = 5,
		Fatigue = 12,
		MinRange = 1,
		MaxRange = 1
	}
});
