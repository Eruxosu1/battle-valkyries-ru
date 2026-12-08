// Demon Night clan movement (TZ 3, stage I). Скользит из тени на 1-3 клетки в свободную клетку.
// Movement is a skill like the others: it spends the movement pool (TZ 6), never walks.
this.demon_clan07_shadow_walk <- this.inherit("scripts/skills/actives/demon_night/demon_move_base", {
	m = {
		ID = "bv_demon_night.clan.07.shadow_walk",
		Name = "Теневая поступь",
		Description = "Теневая поступь (клановое перемещение).",
		Mode = "free",
		MinRange = 1,
		MaxRange = 3,
		Cost = 3,
		Cooldown = 2,
		Once = false
	}
});
