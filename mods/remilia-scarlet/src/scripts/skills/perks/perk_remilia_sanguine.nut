// Perk: Blood Art: Sanguine. Unlocks the Sanguine Blood Art. See remilia_art_perk + remilia/perks.nut.
this.perk_remilia_sanguine <- this.inherit("scripts/skills/perks/remilia_art_perk", {
	function create()
	{
		this.m.ArtKey = "Sanguine";
		this.m.PerkConst = "RemiliaSanguine";
		this.remilia_art_perk.create();
	}
});

