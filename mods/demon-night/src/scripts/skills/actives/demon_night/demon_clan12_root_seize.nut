// Demon Night clan ability (Цветущий мертвец, TZ 3, stage I). Клан 12. Корни обвивают цель (связывание позже).
// Pattern: single. Numbers are placeholders until balance (TZ: balance comes last).
this.demon_clan12_root_seize <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.clan.12.root_seize",
		Name = "Корневой захват",
		Description = "Корневой захват (клановая способность).",
		Pattern = "single",
		DmgMin = 12,
		DmgMax = 18,
		Cost = 4,
		Fatigue = 10,
		MinRange = 1,
		MaxRange = 2
	}
});
