// Battle Valkyries keeps a registry of skills its shared adapter must leave alone (ValkyrieOpaqueCombatSkillIDs).
// Demon skills are not valkyrie skills: their attacks call attackEntity several times (multi-hit, lines, zones),
// which the adapter cannot split, and the adapter raised "the index '2' does not exist" on every one of them, so
// the damage never landed. Each demon skill registers its own ID here, at creation, when Battle Valkyries is loaded.
::BVDemonNight.OpaqueSkills <- {
	function register( _id )
	{
		if (typeof _id != "string" || _id == "") return;
		try { ::BattleValkyries.registerValkyrieOpaqueCombatSkillID(_id); }
		catch (e) { ::logInfo("[Demon Night][Skill] opaque registration skipped for " + _id + ": " + e); }
	}
};
