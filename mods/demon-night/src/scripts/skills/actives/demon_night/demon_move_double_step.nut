// Demon Night movement skill: Двойной Шаг (mode line, range 2-2, cost 2, cooldown 3). approx: one 2-tile step, not two steps.
this.demon_move_double_step <- this.inherit("scripts/skills/actives/demon_night/demon_move_base", {
	m = {
		ID = "bv_demon_night.move.double_step",
		Name = "Двойной Шаг",
		Description = "Двойной Шаг: перемещение демона (approx: one 2-tile step, not two steps).",
		Mode = "line",
		MinRange = 1,
		MaxRange = 2,
		Cost = 2,
		Cooldown = 3,
		Once = false
	},

	function create()
	{
		::BVDemonNight.OpaqueSkills.register(this.m.ID);
		this.demon_move_base.create();
		this.m.ID = "bv_demon_night.move.double_step";
		this.m.Name = "Двойной Шаг";
	}
});
