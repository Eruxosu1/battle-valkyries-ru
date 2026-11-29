// Finsterfang of Rosenberg - the ancestral legendary Fencing Sword of the Rosenberg clan. Inherits
// the vanilla fencing sword (keeps its model + Slash/Thrust/Riposte skillset), then overrides the
// stats and adds the "Blood-Drinking Steel" repair-on-kill effect. Awarded by the Rosenberg Ruin
// Castle (built separately); a debug config flag can drop one into the First Kindred's stash.
//
// Special abilities still to come (Phase 2): -1 AP on sword skills, and Kindred-only equip.
this.remilia_finsterfang <- this.inherit("scripts/items/weapons/fencing_sword", {
	m = {},
	function create()
	{
		this.fencing_sword.create();

		this.m.ID = "weapon.remilia_finsterfang";
		this.m.Name = "Finster's Fang of Rosenberg";
		this.m.Description = "Rosenberg The clan's ancestral blade, a fencing sword forged from pitch black steel, thirsts for blood like its wielder. It repairs itself with the blood of the dead.";

		this.m.Value = 20000;
		this.m.RegularDamage = 80;
		this.m.RegularDamageMax = 90;
		this.m.DirectDamageMult = 0.30;
		this.m.ArmorDamageMult = 1.0;
		this.m.StaminaModifier = -8;
		this.m.Condition = 150.0;
		this.m.ConditionMax = 150.0;
		// "Blood-Drinking Steel" repair-on-kill is handled by the Kindred trait's onTargetKilled
		// (Finsterfang is Kindred-only, so the wielder always has the trait).
	}
});

