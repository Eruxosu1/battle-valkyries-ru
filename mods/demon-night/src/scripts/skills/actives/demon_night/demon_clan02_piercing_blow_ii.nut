// Demon Night stage II clan ability (TZ 4, Они). Клан 02. Два пробивающих удара.
// Awakened form: more hits, own damage. Numbers are placeholders until balance.
this.demon_clan02_piercing_blow_ii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.clan.02.piercing_blow_ii",
		Name = "Пробивной удар (пробуждённый)",
		Description = "Пробивной удар, пробуждённая форма (II уровень).",
		Pattern = "single",
		Hits = 2,
		DmgMin = 18,
		DmgMax = 24,
		Cost = 5,
		Fatigue = 12,
		MinRange = 1,
		MaxRange = 1
	}
});
