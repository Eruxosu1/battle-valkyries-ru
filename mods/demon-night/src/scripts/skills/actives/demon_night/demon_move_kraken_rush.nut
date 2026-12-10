// Demon Night movement skill: Рывок Кракена (mode line, range 3-6, cost 4, cooldown 3). exact: straight line, no knockback.
this.demon_move_kraken_rush <- this.inherit("scripts/skills/actives/demon_night/demon_move_base", {
	m = {
		ID = "bv_demon_night.move.kraken_rush",
		Name = "Рывок Кракена",
		Description = "Рывок Кракена: перемещение демона (exact: straight line, no knockback).",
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
		this.m.ID = "bv_demon_night.move.kraken_rush";
		this.m.Name = "Рывок Кракена";
	}
});
