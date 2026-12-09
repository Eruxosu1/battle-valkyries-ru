// Demon Night stage II clan ability (TZ 4, clan 01). Клан 01. Рывок на 2–4 клетки и два удара.
// Awakened form: more hits, own damage. Numbers are placeholders until balance.
this.demon_clan01_hunt_dash_ii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.clan.01.hunt_dash_ii",
		Name = "Охотничий рывок (пробуждённый)",
		Description = "Охотничий рывок, пробуждённая форма (II уровень).",
		Pattern = "pounce",
		Hits = 2,
		DmgMin = 14,
		DmgMax = 20,
		Cost = 5,
		Fatigue = 12,
		MinRange = 2,
		MaxRange = 4
	}
});
