// Demon Night movement skill: Призрачный Круг (mode free, range 2-2, cost 2, cooldown 2). approx: any tile at range 2, not a ring around the target.
this.demon_move_ghost_ring <- this.inherit("scripts/skills/actives/demon_night/demon_move_base", {
	m = {
		ID = "bv_demon_night.move.ghost_ring",
		Name = "Призрачный Круг",
		Description = "Призрачный Круг: перемещение демона (approx: any tile at range 2, not a ring around the target).",
		Mode = "free",
		MinRange = 1,
		MaxRange = 2,
		Cost = 2,
		Cooldown = 2,
		Once = false
	},

	function create()
	{
		::BVDemonNight.OpaqueSkills.register(this.m.ID);
		this.demon_move_base.create();
		this.m.ID = "bv_demon_night.move.ghost_ring";
		this.m.Name = "Призрачный Круг";
	}
});
