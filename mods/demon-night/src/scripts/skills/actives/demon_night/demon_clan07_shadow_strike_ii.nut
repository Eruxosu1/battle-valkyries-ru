// Demon Night stage II clan ability (TZ 4, clan 07). Клан 07. Два удара из тени.
// Awakened form: more hits, own damage. Numbers are placeholders until balance.
this.demon_clan07_shadow_strike_ii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.clan.07.shadow_strike_ii",
		Name = "Удар из сумрака (пробуждённый)",
		Description = "Удар из сумрака, пробуждённая форма (II уровень).",
		Pattern = "single",
		Hits = 2,
		DmgMin = 16,
		DmgMax = 24,
		Cost = 4,
		Fatigue = 10,
		MinRange = 1,
		MaxRange = 1
	}
});
