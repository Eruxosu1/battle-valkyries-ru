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
		::logInfo("[Demon Night][Demon] onInit hp config=" + hp + " set=" + this.m.Hitpoints);
	}

	// Demons do not carry weapons. The parent would hand out a random weapon set.
	function assignRandomEquipment()
	{
	}
});
