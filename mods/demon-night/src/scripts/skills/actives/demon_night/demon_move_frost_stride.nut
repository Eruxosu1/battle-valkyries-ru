// Demon Night movement skill: Ледяная Поступь (mode line, range 4-6, cost 4, cooldown 3). exact: straight line.
this.demon_move_frost_stride <- this.inherit("scripts/skills/actives/demon_night/demon_move_base", {
	m = {
		ID = "bv_demon_night.move.frost_stride",
		Name = "Ледяная Поступь",
		Description = "Ледяная Поступь: перемещение демона (exact: straight line).",
		Mode = "line",
		MinRange = 1,
		MaxRange = 6,
		Cost = 4,
		Cooldown = 3,
		Once = false
	},

	function create()
	{
		::BVDemonNight.OpaqueSkills.register(this.m.ID);
		this.demon_move_base.create();
		this.m.ID = "bv_demon_night.move.frost_stride";
		this.m.Name = "Ледяная Поступь";
	}
});
