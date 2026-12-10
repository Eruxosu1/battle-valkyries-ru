// Demon Night movement skill: Раскол Пространства (mode free, range 4-8, cost 5, cooldown 99). approx: once per battle, no vision rule.
this.demon_move_rift <- this.inherit("scripts/skills/actives/demon_night/demon_move_base", {
	m = {
		ID = "bv_demon_night.move.rift",
		Name = "Раскол Пространства",
		Description = "Раскол Пространства: перемещение демона (approx: once per battle, no vision rule).",
		Mode = "free",
		MinRange = 1,
		MaxRange = 8,
		Cost = 5,
		Cooldown = 1,
		Once = true
	},

	function create()
	{
		::BVDemonNight.OpaqueSkills.register(this.m.ID);
		this.demon_move_base.create();
		this.m.ID = "bv_demon_night.move.rift";
		this.m.Name = "Раскол Пространства";
	}
});
