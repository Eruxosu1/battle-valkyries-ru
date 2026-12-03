// MSU settings page. Keep setting IDs stable (MSU stores them by mod + id).
local d = ::BVDemonNight.Config.Settings;
local page = ::BVDemonNight.Mod.ModSettings.addPage("DemonNight", "Demon Night");
page.addTitle("dn_main_title", "Night attacks");
page.addBooleanSetting("EnableDemonNight", d.EnableDemonNight, "Enable Demon Night")
	.setDescription("Night demon attacks grow stronger the longer the company stays in one region. Needs Battle Valkyries.");
page.addBooleanSetting("DryRun", d.DryRun, "Dry run (log only)")
	.setDescription("Only writes attack decisions to log.html; no demons are spawned. Used while the mod is being built.");
page.addRangeSetting("AttackIntervalNights", d.AttackIntervalNights, 1, 4, 1, "Nights between attacks")
	.setDescription("Default 2. Attacks happen every night when the company camps near a city.");
page.addRangeSetting("NearCityTiles", d.NearCityTiles, 2, 12, 1, "Near-city distance (tiles)")
	.setDescription("Within this distance of a settlement (but not inside it) demons attack every night.");
page.addRangeSetting("RegionLeaveHours", d.RegionLeaveHours, 2, 48, 2, "Hours to leave a region")
	.setDescription("How long the company must stay in another biome before the night counter resets.");
page.addTitle("dn_debug_title", "Debug");
page.addBooleanSetting("DebugLog", d.DebugLog, "Verbose log")
	.setDescription("Write Demon Night decisions to log.html.");
page.addBooleanSetting("DebugProbe", d.DebugProbe, "Probe game constants")
	.setDescription("Once per session, dump terrain types, AI behaviors and other lists to log.html.");
page.addBooleanSetting("DebugDamageMeter", d.DebugDamageMeter, "Damage meter")
	.setDescription("Log the company's damage per round against enemies, split by damage class. Used to calibrate demon durability.");
page.addRangeSetting("DebugForceNight", d.DebugForceNight, 0, 30, 1, "Force night number")
	.setDescription("0 = off. Otherwise the next nightfall counts as this night and always plans an attack.");
