// Demon Night movement skill: Прыжок Луны (mode free, range 3-4, cost 4, cooldown 2). approx: no landing hit.
this.demon_move_moon_leap <- this.inherit("scripts/skills/actives/demon_night/demon_move_base", {
	m = {
		ID = "bv_demon_night.move.moon_leap",
		Name = "Прыжок Луны",
		Description = "Прыжок Луны: перемещение демона (approx: no landing hit).",
		Mode = "free",
		MinRange = 1,
		MaxRange = 4,
		Cost = 4,
		Cooldown = 2,
		Once = false
	},

	function create()
	{
		::BVDemonNight.OpaqueSkills.register(this.m.ID);
		this.demon_move_base.create();
		this.m.ID = "bv_demon_night.move.moon_leap";
		this.m.Name = "Прыжок Луны";
	}
});
