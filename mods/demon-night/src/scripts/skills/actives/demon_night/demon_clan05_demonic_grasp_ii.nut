// Demon Night stage II clan ability (TZ 4, Они). Клан 05. Два захвата.
// Awakened form: more hits, own damage. Numbers are placeholders until balance.
this.demon_clan05_demonic_grasp_ii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.clan.05.demonic_grasp_ii",
		Name = "Демонический захват (пробуждённый)",
		Description = "Демонический захват, пробуждённая форма (II уровень).",
		Pattern = "single",
		Hits = 2,
		DmgMin = 12,
		DmgMax = 18,
		Cost = 4,
		Fatigue = 10,
		MinRange = 1,
		MaxRange = 1
	}
});
