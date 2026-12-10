// Demon Night movement skill: Тень за Спиной (mode adjacent_enemy, range 1-3, cost 3, cooldown 2). approx: no defence debuff.
this.demon_move_behind_shadow <- this.inherit("scripts/skills/actives/demon_night/demon_move_base", {
	m = {
		ID = "bv_demon_night.move.behind_shadow",
		Name = "Тень за Спиной",
		Description = "Тень за Спиной: перемещение демона (approx: no defence debuff).",
		Mode = "adjacent_enemy",
		MinRange = 1,
		MaxRange = 3,
		Cost = 3,
		Cooldown = 2,
		Once = false
	},

	function create()
	{
		::BVDemonNight.OpaqueSkills.register(this.m.ID);
		this.demon_move_base.create();
		this.m.ID = "bv_demon_night.move.behind_shadow";
		this.m.Name = "Тень за Спиной";
	}
});
