// Vanilla bleeding (skills/effects/bleeding_effect.nut) applies its damage at turn end and leaves a unit at 0 HP
// alive until the next turn, which left two corpses. Finish the unit at once when the bleed takes it to 0 HP.
::BVDemonNight.MH.hook("scripts/skills/effects/bleeding_effect", function(q) {
	q.applyDamage = @(__original) function()
	{
		__original();
		try
		{
			local a = this.getContainer().getActor();
			if (a != null && a.isAlive() && a.getHitpoints() <= 0)
			{
				::logInfo("[Demon Night][Death] bleed kill at once: " + a.getName());
				a.kill(null, this, this.Const.FatalityType.None);
			}
		}
		catch (e) { ::logInfo("[Demon Night][Death] bleed kill skipped: " + e); }
	};
});
