// Phase B: the 5 unlockable Blood Art perks. Registers custom perks with Legends' perk system
// (::Const.Perks.addPerkDefObjects) so they can live in Lorelei's perk tree and be bought with
// perk points. Each perk grants its Blood Art on onAdded (see scripts/skills/perks/remilia_art_perk).

// Icons shared with the Blood Art skills so the perks are instantly recognizable. Legends shows
// the Icon when the perk IS taken (coloured) and IconDisabled when it is NOT (greyed) - so using
// the coloured drop + its _bw variant is what makes a bought perk look different from an unbought one.
::Remilia.PerkIcon <- "skills/status_effect_01.png";
::Remilia.PerkIconDisabled <- "skills/status_effect_01_bw.png";

// Legacy Bloodfiend art perks are disabled for the Remilia overhaul. The old scripts stay in the
// mod for save compatibility, but new Remilia starts use only the phase kit from phases.nut.
::Remilia.ArtPerks <- [];

// Re-entry guard for the background getPerkTree injection (addPerk re-calls getPerkTree).
::Remilia.IsBuildingTree <- false;

// Map a perk-const -> ArtKey, used by the generic perk to know which Art to grant.
::Remilia.PerkArtKey <- {};
foreach( p in ::Remilia.ArtPerks )
{
	::Remilia.PerkArtKey[p.Const] <- p.ArtKey;
}

// Register the perk definitions with Legends (only if Legends' perk system is present).
if (("Const" in ::getroottable()) && ("Perks" in ::Const) && ("addPerkDefObjects" in ::Const.Perks))
{
	local defs = [];

	foreach( p in ::Remilia.ArtPerks )
	{
		// onCreate pulls the perk Name/Description from ::Const.Strings.PerkName/PerkDescription
		// keyed by Const - so we MUST register those strings or the perk shows up nameless.
		local desc = "Unlock active skills:" + p.Name + "。";
		try { desc = ::Remilia.Config.Arts[p.ArtKey].Desc; } catch (e) {}

		try
		{
			::Const.Strings.PerkName[p.Const] <- p.Name;
			::Const.Strings.PerkDescription[p.Const] <- desc;
		}
		catch (e) {}

		defs.push({
			ID = "perk.remilia_" + p.ArtKey,
			Script = "scripts/skills/perks/perk_remilia_" + p.ArtKey.tolower(),
			Name = p.Name,
			Tooltip = desc,
			Icon = ::Remilia.PerkIcon,
			IconDisabled = ::Remilia.PerkIconDisabled,
			Const = p.Const
		});
	}

	try
	{
		::Const.Perks.addPerkDefObjects(defs);
		::Remilia.log("registered " + defs.len() + " Blood Art perks");
	}
	catch (e)
	{
		::Remilia.log("perk registration error: " + e);
	}
}
else
{
	::Remilia.log("Legends perk system not found; Blood Art perks not registered");
}

