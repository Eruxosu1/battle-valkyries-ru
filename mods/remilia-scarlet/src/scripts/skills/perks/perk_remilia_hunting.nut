// Perk: Blood Art: Hunting. Unlocks the Hunting Blood Art. See remilia_art_perk + remilia/perks.nut.
this.perk_remilia_hunting <- this.inherit("scripts/skills/perks/remilia_art_perk", {
	function create()
	{
		this.m.ArtKey = "Hunting";
		this.m.PerkConst = "RemiliaHunting";
		this.remilia_art_perk.create();
	}
});

