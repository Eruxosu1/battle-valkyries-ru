// Remilias drink blood, not rations, and serve their sire for blood, not coin - a Kindred
// consumes no provisions and takes no daily wage. The company totals sum each brother's
// getDailyFood()/getDailyCost(), so returning 0 for a Kindred removes it from both.
::Remilia.MH.hook("scripts/entity/tactical/player", function(q) {
	q.getDailyFood = @(__original) function()
	{
		try { if (::Remilia.isKindred(this)) return 0.0; }
		catch (e) {}
		return __original();
	}

	q.getDailyCost = @(__original) function()
	{
		try { if (::Remilia.isKindred(this)) return 0; }
		catch (e) {}
		return __original();
	}
});

