// Demon Night stage II clan ability (TZ 4, Они). Клан 04. Скачок и второй удар.
// Awakened form: more hits, own damage. Numbers are placeholders until balance.
this.demon_clan04_ash_leap_ii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.clan.04.ash_leap_ii",
		Name = "Пепельный скачок (пробуждённый)",
		Description = "Пепельный скачок, пробуждённая форма (II уровень).",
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
