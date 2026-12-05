// Makes the vanilla AI treat a far-shot demon as a ranged unit. This is the same method Battle Valkyries uses for
// its ranged valkyries (valkyrie_ranged_threat_ai.nut): the actor reports a ranged weapon and an ideal range, so the
// standard ranged behaviour and skill evaluation run. The demon does not need a weapon for this.
// Only actors flagged BVDemonRanged (given the far shot at creation) are changed.
::BVDemonNight.MH.hook("scripts/entity/tactical/actor", function(q) {

	q.getRangedWeaponInfo = @(__original) function()
	{
		local info = __original();
		if (this.getFlags().get("BVDemonRanged") != true || info == null) return info;
		local range = ::BVDemonNight.Config.DemonRangedMaxRange;
		info.HasRangedWeapon = true;
		info.IsTrueRangedWeapon = true;
		info.Range = ::Math.max(info.Range, range);
		info.RangeWithLevel = ::Math.max(info.RangeWithLevel, range);
		return info;
	};

	q.hasRangedWeapon = @(__original) function( _trueRangedOnly = false )
	{
		if (this.getFlags().get("BVDemonRanged") == true) return true;
		return __original(_trueRangedOnly);
	};

	q.getIdealRange = @(__original) function()
	{
		local range = __original();
		if (this.getFlags().get("BVDemonRanged") != true) return range;
		return ::Math.max(range, ::BVDemonNight.Config.DemonRangedIdealRange);
	};
});
