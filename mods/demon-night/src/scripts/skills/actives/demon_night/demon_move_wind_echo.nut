// Demon Night movement skill: Эхо Ветра (mode free, range 2-6, cost 4, cooldown 3). approx: no darkness rule.
this.demon_move_wind_echo <- this.inherit("scripts/skills/actives/demon_night/demon_move_base", {
	m = {
		ID = "bv_demon_night.move.wind_echo",
		Name = "Эхо Ветра",
		Description = "Эхо Ветра: перемещение демона (approx: no darkness rule).",
		Mode = "free",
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
		this.m.ID = "bv_demon_night.move.wind_echo";
		this.m.Name = "Эхо Ветра";
	}
});
