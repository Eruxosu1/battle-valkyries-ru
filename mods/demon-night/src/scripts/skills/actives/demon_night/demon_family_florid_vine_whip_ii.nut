// Demon Night stage II family attack (TZ 4, Флориды). Два хлёсткий удара лианой.
// Awakened form: more hits, own damage. Numbers are placeholders until balance.
this.demon_family_florid_vine_whip_ii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.attack.florid.vine_whip_ii",
		Name = "Хлыст лианы (пробуждённый)",
		Description = "Хлыст лианы, пробуждённая форма (II уровень).",
		Pattern = "single",
		Hits = 2,
		DmgMin = 10,
		DmgMax = 16,
		Cost = 4,
		Fatigue = 10,
		MinRange = 1,
		MaxRange = 2
	}
});
