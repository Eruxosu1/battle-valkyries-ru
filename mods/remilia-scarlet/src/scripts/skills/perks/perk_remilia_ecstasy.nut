// Perk: Blood Art: Ecstasy. Unlocks the Ecstasy Blood Art. See remilia_art_perk + remilia/perks.nut.
this.perk_remilia_ecstasy <- this.inherit("scripts/skills/perks/remilia_art_perk", {
	function create()
	{
		this.m.ArtKey = "Ecstasy";
		this.m.PerkConst = "RemiliaEcstasy";
		this.remilia_art_perk.create();
	}
});

