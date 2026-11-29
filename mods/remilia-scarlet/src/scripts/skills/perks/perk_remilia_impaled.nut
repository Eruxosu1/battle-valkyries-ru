// Perk: Blood Art: Impaled. Unlocks the Impaled Blood Art. See remilia_art_perk + remilia/perks.nut.
this.perk_remilia_impaled <- this.inherit("scripts/skills/perks/remilia_art_perk", {
	function create()
	{
		this.m.ArtKey = "Impaled";
		this.m.PerkConst = "RemiliaImpaled";
		this.remilia_art_perk.create();
	}
});

