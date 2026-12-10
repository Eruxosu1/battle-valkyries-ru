// Demon Night movement skill: Перекрёсток Ночи (mode free, range 2-3, cost 2, cooldown 2). approx: no darkness rule.
this.demon_move_night_crossing <- this.inherit("scripts/skills/actives/demon_night/demon_move_base", {
	m = {
		ID = "bv_demon_night.move.night_crossing",
		Name = "Перекрёсток Ночи",
		Description = "Перекрёсток Ночи: перемещение демона (approx: no darkness rule).",
		Mode = "free",
		MinRange = 1,
		MaxRange = 3,
		Cost = 2,
		Cooldown = 2,
		Once = false
	},

	function create()
	{
		::BVDemonNight.OpaqueSkills.register(this.m.ID);
		this.demon_move_base.create();
		this.m.ID = "bv_demon_night.move.night_crossing";
		this.m.Name = "Перекрёсток Ночи";
	}
});
