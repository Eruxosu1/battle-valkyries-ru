// Demon Night movement skill: Погружение в Слизь (mode free, range 2-5, cost 4, cooldown 3). approx: no underground turn.
this.demon_move_slime_sink <- this.inherit("scripts/skills/actives/demon_night/demon_move_base", {
	m = {
		ID = "bv_demon_night.move.slime_sink",
		Name = "Погружение в Слизь",
		Description = "Погружение в Слизь: перемещение демона (approx: no underground turn).",
		Mode = "free",
		MinRange = 1,
		MaxRange = 5,
		Cost = 4,
		Cooldown = 3,
		Once = false
	},

	function create()
	{
		::BVDemonNight.OpaqueSkills.register(this.m.ID);
		this.demon_move_base.create();
		this.m.ID = "bv_demon_night.move.slime_sink";
		this.m.Name = "Погружение в Слизь";
	}
});
