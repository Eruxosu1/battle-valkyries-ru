// Defensive guard for tactical AI behaviors that read the acting unit's weapon damage.
//
// Several vanilla/Legends behaviors call getDamage() on the unit's mainhand weapon inside
// onEvaluate. For a unit with NO mainhand weapon (animals - direwolves, warhounds, hyenas, wardogs)
// this reads getDamage() on a null item and throws "the index 'getDamage' does not exist". The AI
// retries every frame, flooding the log and SOFT-LOCKING combat (seen in beast-heavy bandit and
// barbarian fights). A weaponless unit cannot use a weapon-based behavior anyway, so we skip it
// (return 0 = "don't use this behavior") BEFORE the vanilla code runs - which also sidesteps the
// fact that onEvaluate may be a generator (a try/catch around the call wouldn't catch a throw
// raised on resume). This is a general stability fix and applies to all combat, not just Kindred.
//
// If another behavior ever throws the same getDamage error, add its script path to the list below.

::Remilia.WeaponGuardBehaviors <- [
	"scripts/ai/tactical/behaviors/ai_defend_riposte",
	"scripts/ai/tactical/behaviors/ai_adrenaline",
	"scripts/ai/tactical/behaviors/ai_defend_shieldwall"
];

foreach( path in ::Remilia.WeaponGuardBehaviors )
{
	try
	{
		::Remilia.MH.hook(path, function(q) {
			q.onEvaluate = @(__original) function( _entity )
			{
				try
				{
					if (_entity == null || _entity.getMainhandItem() == null)
					{
						return 0;
					}
				}
				catch (e)
				{
					// If we can't even read the weapon, the behavior isn't viable - skip it.
					return 0;
				}
				try { return __original(_entity); } catch (e2) { return 0; }
			}
		});
	}
	catch (e) { ::Remilia.log("weapon guard: could not hook " + path + " (" + e + ")"); }
}

::Remilia.log("null-weapon AI guard installed on " + ::Remilia.WeaponGuardBehaviors.len() + " behaviors");

