// Demon Night clan ability (Цветущий мертвец, TZ 3, stage I). Клан 12. Удар, восстанавливающий часть здоровья (регенерация позже).
// Pattern: single. Numbers are placeholders until balance (TZ: balance comes last).
this.demon_clan12_bloom_restore <- this.inherit("scripts/skills/actives/demon_night/demon_attack_base", {
	m = {
		ID = "bv_demon_night.clan.12.bloom_restore",
		Name = "Цветочное восстановление",
		Description = "Цветочное восстановление (клановая способность).",
		Pattern = "single",
		DmgMin = 10,
		DmgMax = 14,
		Cost = 4,
		Fatigue = 10,
		MinRange = 1,
		MaxRange = 1
	}
});
