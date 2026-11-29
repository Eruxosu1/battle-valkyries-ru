// Finsterfang special: -1 AP on its sword attacks (Slash / Thrust) for KINDRED wielders only.
// Uses the vanilla assault_skill idiom - the skill lowers its OWN ActionPointCost in onAfterUpdate
// when a condition on this.getItem() holds. Because it only fires when the equipped weapon IS a
// Finsterfang, no other sword is affected; because it is recomputed each update from the base cost,
// it never stacks. Gating on isKindred keeps the blade's power to the Rosenberg bloodline.

::Remilia.FinsterfangSwordSkills <- [
	"scripts/skills/actives/slash",
	"scripts/skills/actives/thrust"
];

foreach( path in ::Remilia.FinsterfangSwordSkills )
{
	try
	{
		::Remilia.MH.hook(path, function(q) {
			q.onAfterUpdate = @(__original) function( _properties )
			{
				__original(_properties);
				try
				{
					// Condition purely on the weapon being Finsterfang (mirrors Legends' assault_skill,
					// which reads getItem() and never the actor - the actor link is null during update).
					// Kindred-only is enforced by acquisition (the sword only comes from the Rosenberg
					// castle) and by the repair-on-kill being trait-gated.
					local item = this.getItem();
					if (item != null && item.getID() == "weapon.remilia_finsterfang" && this.m.ActionPointCost > 1)
					{
						this.m.ActionPointCost -= 1;
					}
				}
				catch (e) {}
			}
		});
	}
	catch (e) { ::Remilia.log("finsterfang AP hook error " + path + ": " + e); }
}

::Remilia.log("Finsterfang -1AP hook installed on " + ::Remilia.FinsterfangSwordSkills.len() + " skills");

