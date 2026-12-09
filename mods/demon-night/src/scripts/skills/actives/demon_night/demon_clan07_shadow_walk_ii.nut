// Demon Night stage II clan movement (TZ 4, clan 07). Клан 07. Шаг из тени на 1–4 клетки (на одну дальше, чем I уровень).
// Awakened form: a longer step. Movement still spends the movement pool (TZ 6), never walks.
this.demon_clan07_shadow_walk_ii <- this.inherit("scripts/skills/actives/demon_night/demon_move_base", {
	m = {
		ID = "bv_demon_night.clan.07.shadow_walk_ii",
		Name = "Теневая поступь (пробуждённая)",
		Description = "Теневая поступь, пробуждённая форма (II уровень).",
		Mode = "free",
		MinRange = 1,
		MaxRange = 4,
		Cost = 3,
		Cooldown = 2,
		Once = false
	}
});
