// MSU settings page (русский интерфейс). Keep setting IDs stable: MSU stores values by mod + id.
local d = ::BVDemonNight.Config.Settings;
local page = ::BVDemonNight.Mod.ModSettings.addPage("DemonNight", "Ночные демоны");
page.addTitle("dn_main_title", "Ночные нападения");
page.addBooleanSetting("EnableDemonNight", d.EnableDemonNight, "Включить ночных демонов")
	.setDescription("Ночные нападения демонов. Чем дольше отряд находится в одном регионе, тем сильнее демоны. Нужна Battle Valkyries.");
page.addBooleanSetting("DryRun", d.DryRun, "Тестовый режим (только лог)")
	.setDescription("Только записывает решения о нападениях в log.html, демоны не появляются. Используется во время разработки.");
page.addRangeSetting("AttackIntervalNights", d.AttackIntervalNights, 1, 4, 1, "Ночей между нападениями")
	.setDescription("По умолчанию 2. Рядом с городом нападения происходят каждую ночь.");
page.addRangeSetting("NearCityTiles", d.NearCityTiles, 2, 12, 1, "Расстояние до города (клеток)")
	.setDescription("В этом радиусе от поселения (но не внутри него) демоны нападают каждую ночь.");
page.addRangeSetting("RegionLeaveHours", d.RegionLeaveHours, 2, 48, 2, "Часов, чтобы сменить регион")
	.setDescription("Сколько часов отряд должен провести в другом биоме, чтобы счётчик ночей сбросился.");
page.addTitle("dn_debug_title", "Отладка");
page.addBooleanSetting("DebugLog", d.DebugLog, "Подробный лог")
	.setDescription("Записывать решения Demon Night в log.html.");
page.addBooleanSetting("DebugProbe", d.DebugProbe, "Проверка констант игры")
	.setDescription("Один раз за сессию записывать в log.html типы местности, ИИ и другие списки игры.");
page.addBooleanSetting("DebugDamageMeter", d.DebugDamageMeter, "Замер урона")
	.setDescription("Записывать урон отряда по врагам за каждый раунд и класс урона. Нужен для настройки HP демонов.");
page.addRangeSetting("DebugForceNight", d.DebugForceNight, 0, 30, 1, "Принудительная ночь")
	.setDescription("0 = выключено. Иначе следующая ночь считается этой ночью и всегда запускает нападение.");
