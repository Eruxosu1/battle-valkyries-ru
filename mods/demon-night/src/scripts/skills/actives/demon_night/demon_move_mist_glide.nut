// Demon Night movement skill: Скольжение Тумана (mode free, range 2-2, cost 2, cooldown 2). approx: passes obstacles, no terrain rule.
this.demon_move_mist_glide <- this.inherit("scripts/skills/actives/demon_night/demon_move_base", {
	m = {
		ID = "bv_demon_night.move.mist_glide",
		Name = "Скольжение Тумана",
		Description = "Скольжение Тумана: перемещение демона (approx: passes obstacles, no terrain rule).",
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
		this.m.ID = "bv_demon_night.move.mist_glide";
		this.m.Name = "Скольжение Тумана";
	}
});
