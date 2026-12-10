// Demon Night movement skill: Теневой Шаг (mode line, range 2-4, cost 3, cooldown 2). exact.
this.demon_move_shadow_step <- this.inherit("scripts/skills/actives/demon_night/demon_move_base", {
	m = {
		ID = "bv_demon_night.move.shadow_step",
		Name = "Теневой Шаг",
		Description = "Теневой Шаг: перемещение демона (exact).",
		Mode = "line",
		MinRange = 1,
		MaxRange = 4,
		Cost = 3,
		Cooldown = 2,
		Once = false
	},

	function create()
	{
		::BVDemonNight.OpaqueSkills.register(this.m.ID);
		this.demon_move_base.create();
		this.m.ID = "bv_demon_night.move.shadow_step";
		this.m.Name = "Теневой Шаг";
	}
});
