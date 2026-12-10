// Demon Night movement skill: Исчезновение и Удар (mode free, range 2-5, cost 4, cooldown 3). approx: no strike on arrival.
this.demon_move_vanish_strike <- this.inherit("scripts/skills/actives/demon_night/demon_move_base", {
	m = {
		ID = "bv_demon_night.move.vanish_strike",
		Name = "Исчезновение и Удар",
		Description = "Исчезновение и Удар: перемещение демона (approx: no strike on arrival).",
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
		this.m.ID = "bv_demon_night.move.vanish_strike";
		this.m.Name = "Исчезновение и Удар";
	}
});
