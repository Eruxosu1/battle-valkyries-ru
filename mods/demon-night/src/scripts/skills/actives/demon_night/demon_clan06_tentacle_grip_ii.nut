// Demon Night stage II clan ability (TZ 4, Гротескные). Клан 06. Два захвата щупальцем, досягаемость 2.
// Awakened form: more hits, own damage. Numbers are placeholders until balance.
this.demon_clan06_tentacle_grip_ii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.clan.06.tentacle_grip_ii",
		Name = "Щупальцевый захват (пробуждённый)",
		Description = "Щупальцевый захват, пробуждённая форма (II уровень).",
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
