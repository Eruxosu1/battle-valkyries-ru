// Perk: Blood Art: Slash. Unlocks the Slash Blood Art. See remilia_art_perk + remilia/perks.nut.
this.perk_remilia_slash <- this.inherit("scripts/skills/perks/remilia_art_perk", {
	function create()
	{
		this.m.ArtKey = "Slash";
		this.m.PerkConst = "RemiliaSlash";
		this.remilia_art_perk.create();
	}
});

