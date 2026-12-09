// Demon Night clan ability (TZ 3, stage I). Удар когтями с кровотечением (эффект позже).
// Pattern: single. Numbers are placeholders until balance.
this.demon_clan03_bloody_claws <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.clan.03.bloody_claws",
		Name = "Кровавые когти",
		Description = "Кровавые когти (клановая способность).",
		Pattern = "single",
		DmgMin = 14,
		DmgMax = 20,
		Cost = 4,
		Fatigue = 10,
		MinRange = 1,
		MaxRange = 1
	}
});
