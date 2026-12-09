// Demon Night clan ability (TZ 3, stage I). Клан 03. Клановый вариант семейного разлома (имя отличается; см. TZ 3/7).
// Pattern: single. Numbers are placeholders until balance.
this.demon_clan03_crimson_split <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.clan.03.crimson_split",
		Name = "Багровый разлом крови",
		Description = "Багровый разлом крови (клановая способность).",
		Pattern = "single",
		DmgMin = 18,
		DmgMax = 26,
		Cost = 6,
		Fatigue = 14,
		MinRange = 1,
		MaxRange = 1
	}
});
