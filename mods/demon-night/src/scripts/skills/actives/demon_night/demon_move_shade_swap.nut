// Demon Night movement skill: Обмен Тени (mode line, range 2-3, cost 3, cooldown 3). approx: moves, does not swap places.
this.demon_move_shade_swap <- this.inherit("scripts/skills/actives/demon_night/demon_move_base", {
	m = {
		ID = "bv_demon_night.move.shade_swap",
		Name = "Обмен Тени",
		Description = "Обмен Тени: перемещение демона (approx: moves, does not swap places).",
		Mode = "line",
		MinRange = 1,
		MaxRange = 3,
		Cost = 3,
		Cooldown = 3,
		Once = false
	},

	function create()
	{
		::BVDemonNight.OpaqueSkills.register(this.m.ID);
		this.demon_move_base.create();
		this.m.ID = "bv_demon_night.move.shade_swap";
		this.m.Name = "Обмен Тени";
	}
});
