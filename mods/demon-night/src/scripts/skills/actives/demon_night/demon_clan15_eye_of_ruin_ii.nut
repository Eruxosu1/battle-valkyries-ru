// Demon Night stage II clan ability (TZ 4, Окоморфы). Клан 15. Два мощных выстрела.
// Awakened form: more hits, own damage. Numbers are placeholders until balance.
this.demon_clan15_eye_of_ruin_ii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.clan.15.eye_of_ruin_ii",
		Name = "Око разрушения (пробуждённый)",
		Description = "Око разрушения, пробуждённая форма (II уровень).",
		Pattern = "single",
		Hits = 2,
		DmgMin = 18,
		DmgMax = 24,
		Cost = 6,
		Fatigue = 14,
		MinRange = 2,
		MaxRange = 4
	}
});
