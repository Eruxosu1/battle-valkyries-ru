// Demon Night - skeleton (UNTESTED in game). Soft dependency on Battle Valkyries.
::BVDemonNight <- {
	ID = "mod_bv_demon_night",
	Name = "Demon Night",
	Version = "0.9.71",
	MH = null,
	Mod = null,
	Active = false
};
::BVDemonNight.MH = ::Hooks.register(::BVDemonNight.ID, ::BVDemonNight.Version, ::BVDemonNight.Name);
::BVDemonNight.MH.require("mod_msu");
// Ordering tokens only (">id" does not make the mod required).
::BVDemonNight.MH.queue(">mod_msu", ">mod_battle_valkyries", ">mod_legends", function() {
	if (!::Hooks.hasMod("mod_battle_valkyries") || !("BattleValkyries" in ::getroottable()))
	{
		::logInfo("[Demon Night] Battle Valkyries not found - mod inactive");
		return;
	}
	::BVDemonNight.Active = true;
	::BVDemonNight.Mod = ::MSU.Class.Mod(::BVDemonNight.ID, ::BVDemonNight.Version, ::BVDemonNight.Name);
	::include("bv-demon-night/load.nut");
	::logInfo("[Demon Night] active, Battle Valkyries " + ::BattleValkyries.Version);
}, ::Hooks.QueueBucket.VeryLate);
