// Compatibility (v0.9.32): mod_majin_veteran_mastery calls getPerkPoints() on every unit shown in the character UI.
// Summoned units (Battle Valkyries clones, demons) do not have it, so the UI call failed and the active unit's turn
// froze the screen. A neutral method on the actor base (0 perk points) lets the call succeed for them.
// Brothers keep their own getPerkPoints (the player class overrides this one).
::BVDemonNight.MH.hook("scripts/entity/tactical/actor", function(q) {
	if (!("getPerkPoints" in q))
	{
		q.getPerkPoints <- function ()
		{
			return 0;
		};
	}
});
