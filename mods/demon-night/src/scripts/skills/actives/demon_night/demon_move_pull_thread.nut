// Demon Night movement skill: Нить Притяжения (mode adjacent_enemy, range 1-2, cost 3, cooldown 2). exact: lands next to a company unit.
this.demon_move_pull_thread <- this.inherit("scripts/skills/actives/demon_night/demon_move_base", {
	m = {
		ID = "bv_demon_night.move.pull_thread",
		Name = "Нить Притяжения",
		Description = "Нить Притяжения: перемещение демона (exact: lands next to a company unit).",
		Mode = "adjacent_enemy",
		MinRange = 1,
		MaxRange = 2,
		Cost = 3,
		Cooldown = 2,
		Once = false
	},

	function create()
	{
		::BVDemonNight.OpaqueSkills.register(this.m.ID);
		this.demon_move_base.create();
		this.m.ID = "bv_demon_night.move.pull_thread";
		this.m.Name = "Нить Притяжения";
	}
});
