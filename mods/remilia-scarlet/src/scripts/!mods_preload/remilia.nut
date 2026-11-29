// Remilia - play as a vampire in Battle Brothers.
// Registers the mod with Modern Hooks + MSU, then loads the private folder.
::Remilia <- {
	ID = "mod_remilia_scarlet",
	Name = "Red Moon Miss Legends",
	Version = "2.1.0",
	// Modern Hooks object
	MH = null,
	// MSU object
	Mod = null,
}

::Remilia.MH = ::Hooks.register(::Remilia.ID, ::Remilia.Version, ::Remilia.Name);
::Remilia.MH.require("mod_msu");

// On-screen Coven Blood counter for tactical combat (patches the tactical top-bar in JS).
try { ::Hooks.registerLateJS("ui/mods/remilia/remilia_pool_counter.js"); } catch (e) {}

// Flandre (二小姐) - registered as her own Modern Hooks mod so her wrappers are attributed
// separately and her namespace never collides with Remilia's. The shared Scarlet Devil Mansion
// world systems (Kindred Hunters, Rosenberg ruin) are still driven through ::Remilia.
::Flandre <- {
	ID = "mod_flandre_scarlet",
	Name = "Red MoonMiss Second Legends",
	Version = "2.1.0",
	// Modern Hooks object
	MH = null,
}

::Flandre.MH = ::Hooks.register(::Flandre.ID, ::Flandre.Version, ::Flandre.Name);
::Flandre.MH.require("mod_msu");

// Load after MSU and Legends so our hooks wrap their changes.
::Remilia.MH.queue(">mod_msu", ">mod_legends", function()
{
	::Remilia.Mod = ::MSU.Class.Mod(::Remilia.ID, ::Remilia.Version, ::Remilia.Name);
	::include("remilia/load.nut");

	// Flandre loads AFTER Remilia on purpose: flandre/load.nut registers her bust into
	// ::Remilia.SkinBrush, which only exists once remilia/hooks/skin.nut has run.
	try { ::include("flandre/load.nut"); }
	catch (e) { try { ::logInfo("[Flandre] load error: " + e); } catch (e2) {} }
});
