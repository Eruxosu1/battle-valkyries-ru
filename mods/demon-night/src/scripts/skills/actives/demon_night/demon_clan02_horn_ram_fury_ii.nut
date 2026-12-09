// Demon Night stage II clan ability (TZ 4, Они). Клан 02. Два тарана.
// Awakened form: more hits, own damage. Numbers are placeholders until balance.
this.demon_clan02_horn_ram_fury_ii <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.clan.02.horn_ram_fury_ii",
		Name = "Таран рогами ярости (пробуждённый)",
		Description = "Таран рогами ярости, пробуждённая форма (II уровень).",
		Pattern = "pounce",
		Hits = 2,
		DmgMin = 16,
		DmgMax = 22,
		Cost = 5,
		Fatigue = 12,
		MinRange = 2,
		MaxRange = 3
	}
});
