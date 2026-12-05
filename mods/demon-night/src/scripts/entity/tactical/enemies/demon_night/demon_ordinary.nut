// Demon Night: ordinary demon (tactical). Base: the vanilla enemy zombie_knight, same family as the
// Battle Valkyries expanded enemies. Demons do NOT use weapons: equipment is never assigned, and their
// skills are their own (added in stage 3). HP comes from the mod config (OrdinaryHPMax, capped).
this.demon_ordinary <- this.inherit("scripts/entity/tactical/enemies/zombie_knight", {
	m = {},
	function create()
	{
		this.zombie_knight.create();
		this.getFlags().set("BVDemon", true);
		this.getFlags().set("BVDemonKind", "ordinary");
		this.m.Name = "Демон";
	}

	function onInit()
	{
		this.zombie_knight.onInit();
		local hp = ::BVDemonNight.Config.OrdinaryHPMax;
		local p = this.m.BaseProperties;
		p.Hitpoints = hp;
		this.m.Hitpoints = hp;
		this.m.CurrentProperties = clone p;
		// Career stats and other mods (Battle Valkyries shield adapter, career_stats) read a Statistics table on
		// the actor. Demons do not have one, so their attacks raised "the index 'Statistics' does not exist" mid-fight.
		if (!("Statistics" in this)) this.rawset("Statistics", { Kills = 0, Hits = 0, Damage = 0 });
		if (!("Statistics" in this.m)) this.m.rawset("Statistics", { Kills = 0, Hits = 0, Damage = 0 });
		// A share of the ordinary demons carries the far shot (stage 3).
		if (::Math.rand(1, 100) <= ::BVDemonNight.Config.DemonRangedChance)
		{
			this.getSkills().add(this.new("scripts/skills/actives/demon_night/demon_far_shot_skill"));
			this.getFlags().set("BVDemonRanged", true);
			::logInfo("[Demon Night][Ranged] far shot granted to " + this.getName());
		}
		::logInfo("[Demon Night][Demon] onInit hp config=" + hp + " set=" + this.m.Hitpoints);
	}

	// Demons do not carry weapons. The parent would hand out a random weapon set.
	function assignRandomEquipment()
	{
	}
});
