# ARCHITECTURE: как встроиться в Battle Valkyries 4.16.0

Источник: английский zip релиза v4.16.0, разобран локально. Ссылки вида `BV:путь` - путь внутри zip.
Пометки: **[проверено]** - прочитано в исходниках BV; **[проверить]** - исполнитель обязан убедиться сам (в ванильных скриптах Battle Brothers / Legends / MSU), не угадывать.

## 1. Стек и загрузка
- **[проверено]** ID мода: `mod_battle_valkyries`, глобальная таблица `::BattleValkyries` (`BV:scripts/!mods_preload/battle-valkyries.nut`). Регистрация: `::Hooks.register(id, version, name)`, зависимость `MH.require("mod_msu")`, дальше `MH.queue(">mod_msu", function(){ ::include("battle-valkyries/load.nut") })`.
- **[проверено]** BV использует порядковые токены `">mod_legends"` и т.п. без `require`: токен задаёт порядок, но не делает мод обязательным. Так же и мы.
- **[проверено]** Проверка необязательного мода: `::Hooks.hasMod("mod_sellswords")` (`BV:hooks/sellswords_combat_compat.nut`).
- Наш ID: `mod_bv_demon_night`. Папка внутри zip: `bv-demon-night/` (как `battle-valkyries/`). Файл-точка входа: `scripts/!mods_preload/bv-demon-night.nut`.

## 2. Мягкая зависимость («если Valkyries есть в сборке»)
```
::BVDemonNight <- { ID = "mod_bv_demon_night", Name = "Demon Night", Version = "0.1.0", MH = null, Mod = null, Active = false };
::BVDemonNight.MH = ::Hooks.register(::BVDemonNight.ID, ::BVDemonNight.Version, ::BVDemonNight.Name);
::BVDemonNight.MH.require("mod_msu");
::BVDemonNight.MH.queue(">mod_msu", ">mod_battle_valkyries", ">mod_legends", function() {
    if (!::Hooks.hasMod("mod_battle_valkyries") || !("BattleValkyries" in ::getroottable())) return; // без Valkyries - тихо выходим
    ::BVDemonNight.Active = true;
    ::include("bv-demon-night/load.nut");
}, ::Hooks.QueueBucket.VeryLate);
```
Готовый скелет лежит в `src/`. **[проверить]** порядок: наши `::BattleValkyries.*` функции нужны уже при выполнении колбэка, поэтому очередь после BV (токен `>mod_battle_valkyries`), а BV подключает часть хуков в `VeryLate` (`enemy_expansion_spawn.nut`). Нужна проверка по логу, что порядок сработал.

## 3. Лучший образец: Disaster Wheel (ночное нападение «по календарю»)
**[проверено]** `BV:systems/disaster_wheel.nut`, `BV:hooks/disaster_wheel.nut`, `BV:config/disaster_armies.nut`, `BV:scripts/entity/world/parties/battle_valkyries_disaster_party.nut`. Паттерн, который копируем:
1. Состояние - **только в `::World.Flags`** с префиксом (`"mod_battle_valkyries.disaster." + k`), без собственной сериализации. Наш префикс: `"mod_bv_demon_night."`.
2. Опрос: хук `scripts/states/world_state` -> `onUpdate`, раз в 0.5 с реального времени вызывает `service.tick()`; не опрашивать, если открыто меню (`MenuStack.hasBacksteps()`), идёт бой (`CombatProperties != null`) или `getCombatStartTime() != 0`. Сброс опроса в `onDeserialize` и `startNewCampaign`.
3. Условия спавна: нет боя, нет активного контракта (`::World.Contracts.getActiveContract() == null`), игрок на карте.
4. Клетка спавна: BFS по клеткам вокруг игрока на расстоянии 4-8, не занята, не Ocean/Shore, проходима (`nav.findPath`). Функция `spawnTile` - копируем логику.
5. Мировой отряд: `::World.spawnEntity("scripts/entity/world/parties/<наш_отряд>", X, Y)`, фракция из `::World.FactionManager.getFactionOfType(::Const.FactionType.<...>)`, состав через `::Const.World.Common.addTroop(party, { Type = troop }, false, 0)`, где `troop = clone ::Const.World.Spawn.Troops[ключ]` с подменой `troop.Script`, `troop.Name`.
6. Преследование: `intercept_order` с целью `::World.State.getPlayer()`; отряд `IsAlwaysAttackingPlayer = true`, `IsAttackableByAI = false`.
7. Перенос данных в бой: хук `scripts/entity/tactical/tactical_entity_manager` -> `setupEntity(actor, troop)`: читает флаги отряда (`troop.Party.getFlags()`), навешивает трейт/скилл, корректирует HP.
8. Лут/награда: `onDropLootForPlayer` в классе отряда.

## 4. Враги: как BV описывает свои типы
- **[проверено]** Враг = скрипт, наследующий ванильного актёра, например `bv_enemy_brigands_t5 <- inherit("scripts/entity/tactical/enemies/bandit_leader", {...})` (`BV:scripts/entity/tactical/enemies/battle_valkyries/`). Обязательные переопределения: `create`, `onInit`, `assignRandomEquipment`, `addDefaultStatusSprites`, `onFactionChanged`, `onUpdate`, `onAppearanceChanged`, `onDeserialize`, `onDeath`.
- **[проверено]** Каталог/профили: `BV:config/enemy_expansion_catalog.nut` (`ExpandedEnemyGroups`, `Key`, `Tier`, `Troop`, `Art`, `DeathArt`), боевые профили в `enemy_expansion_combat.nut`, логика в `systems/enemy_expansion.nut` (`initializeExpandedEnemy`, `restoreExpandedEnemyCombat`, `equipExpandedEnemy`). **Не** добавлять свои типы в глобальные спавн-таблицы хоста (BV явно этого избегает).
- **[проверено]** Кастомный облик: спрайт `body` с `setBrush(...)`, остальные «бюстовые» спрайты скрываются; образец - `black_city_chloe.nut` (`refreshBlackCityVisual`) и `::BattleValkyries.hideWholeBustCompatibilitySprites(actor, true)` (`BV:hooks/skin_appearance.nut`). Для демонов используем тот же приём.
- **[проверено]** Босс-образец: `black_city_olga.nut` (наследник + смена AIAgent, `IsAffectedByNight = false`, прямые правки `BaseProperties`).
- **[проверено]** Масштабирование от игрока: `BV:hooks/valkyrie_enemy_scaling.nut` (`getValkyrieEnemyLevelThreat()`, `getValkyrieEnemyBudgetRamp()` и т.д.), включается настройкой `EnableValkyrieEnemyScaling`.

## 5. Мир: время, биомы, поселения
- **[проверено]** `::World.getTime()` даёт `.Days`, `.Time`, `.SecondsPerDay`, `.IsDaytime` (используется в BV).
- **[проверено]** Тип клетки: `tile.Type` и `::Const.World.TerrainType.Ocean/Shore` (BV использует).
- **[проверить]** Полный список `::Const.World.TerrainType` (имена снежных, лесных, пустынных типов в ванили и Legends). Исполнитель обязан сначала вывести таблицу в лог и составить маппинг по реальным именам. Начальный маппинг (имена-кандидаты): `winter = Snow, SnowAndForest, Tundra`; `green = Plains, Farmland, Forest, LeaveForest, AutumnForest, Hills, Swamp`; `desert = Desert, Oasis, Steppe`; нейтральные: `Mountains, Shore, Ocean, Impassable, Urban`. Маппинг лежит в конфиге и меняется без правки кода.
- **[проверить]** Поиск ближайшего поселения для правила «возле города» (`::World.EntityManager.getSettlements()` и расстояние `tile.getDistanceTo`). Не делать вывод по памяти.

## 6. Тактика: раунды, рассвет, отступление
- **[проверено]** Номер раунда в BV читается как `::Time.getRound()` (`BV:skills/passives/changyeyue_long_night_skill.nut`); колбэк навыка на новый раунд - `onNewRound()` (много примеров в `BV:skills/effects/`).
- Контроллер боя: скрытый эффект/навык-«контроллер» (образцы: `painted_harbor_controller.nut`, `thirteenth_bell_controller.nut`, `disaster_ward_effect.nut`) вешается на каждого демона, один выбранный «ведущий» считает раунды. Либо хук `scripts/states/tactical_state`. **[проверить]** какой способ надёжнее при гибели ведущего.
- **Рассвет (раунд 26)**: нужен штатный способ завершить бой победой игрока. **[проверить]** в ванильном `scripts/states/tactical_state.nut` (проверка победы, `onBattleEnded`, результат боя); в BV подобного вызова не найдено. Запасной вариант: на старте 26-го раунда убрать всех оставшихся врагов (`removeFromMap`/`die` без лута) - тогда игра сама засчитает победу.
- **Отступление Лун (раунд 22)**: не использовать `MoraleState.Fleeing` (это паника, BV везде проверяет `getMoraleState() == Fleeing` как «недееспособен»). **[проверить]** ванильное поведение `scripts/ai/tactical/behaviors/ai_flee.nut` и как беглецы покидают карту; сделать своё поведение `bv_dn_retreat` на его основе без смены морали.
- **[проверено]** Спавн существ в бою: `::Tactical.spawnEntity("scripts/entity/tactical/enemies/battle_valkyries/<скрипт>", X, Y)` (`painted_harbor_controller.nut`). Для волн.

## 6b. Урон: как отличить валькирию от брата, и где ставить правила
- **[проверено]** Урон навыков валькирий проходит через `::BattleValkyries.applyValkyrieFixedDamage(...)` (`BV:systems/valkyrie_combat_helpers.nut`); BV нормализует «фиксированный» урон внутри `item_container.onBeforeDamageReceived` **после** всех колбэков предметов. Значит, правила демонов нельзя строить на предварительном масштабировании `_hitInfo`: они ставятся **вокруг** оригинального `actor.onDamageReceived` (COMBAT_RULES §8).
- **[проверено]** Источник: `::BattleValkyries.isBattleValkyriesManagedRuntimeSkill(skill)`; именные оружия валькирий - предметы с ID `mod_battle_valkyries.weapon.*` (31 скрипт в `BV:scripts/items/weapons/battle_valkyries/`). Реализовано в `src/bv-demon-night/systems/util.nut` (`isDemonLethalSource`).
- **[проверено]** Запечатывание навыков: эффект на актёре с функцией `blocksValkyrieSkillUse(skill)` (`BV:systems/valkyrie_skill_use_blockers.nut`).
- **[проверено]** Временный контроль над юнитами: `::BattleValkyries.acquireValkyrieTemporaryPlayerControl(...)` (`BV:systems/valkyrie_temporary_control.nut`, образец - Olga/Kafka).

## 6c. Зонд (probe)
Ванильные скрипты игры в открытом доступе не лежат, поэтому недостающие факты берём из самой игры: `systems/probe.nut` пишет в `log.html` строки `[Demon Night][Probe]`: типы местности, константы ИИ, список скриптов ИИ-поведений/агентов, наличие нужных методов у `World.State`, актёра, `Tactical`. Запуск: этап 0, настройка «Probe game constants» (по умолчанию включена). Результат закрывает пометки **[проверить]**.

## 7. Теневые валькирии (самый рискованный узел)
- **[проверено]** Навыки валькирий - **данные**: `::BattleValkyries.ValkyrieSkillCatalog[key]` с полями `RuntimeScript, Name, Description, Icon, Kind (active/passive), Lifetime, Learnable, Tags, Requirements, Spec{AP,Fatigue,Min,Max,Target,Cooldown,Damage,Resolve,Armor,Pierce,Hit,Melee,Weapon,...}` (`BV:config/*_skill_catalog.nut`). Шаблон валькирии: `::BattleValkyries.Valkyries[id]` (`BaseAttributes`, `SkillLoadout`, `SkinID`, ...), скин: `::BattleValkyries.Skins[skinID]` (`Brush`, `DeathBrush`).
- **[проверено]** Создание навыка: `::BattleValkyries.createValkyrieRuntimeSkill(actor, key)` возвращает `{Success, RuntimeSkill}`; требует только, чтобы у актёра были `getSkills()` и `getFlags()` (`BV:systems/valkyrie_skill_service.nut`). Кто игрок-валькирия: `::BattleValkyries.isActorValkyrie(actor)`, id: `::BattleValkyries.getActorValkyrieID(actor)`.
- **[проверено]** API паков: `::BattleValkyries.API.registerPack(def)`, версия 1 (`BV:systems/valkyrie_pack_api.nut`); регистрация закрывается при создании мира (`closeValkyriePackRegistration`). Нам пак **не нужен**: тени - враги, не ростер.
- **[проверить]** Многие навыки BV читают флаги/состояние валькирии (ресурсы, `getActorValkyrieID(owner) == "..."`) и рассчитаны на игрока. Для теней сделать так: (a) enemy-актёр с общим AI-поведением `bv_dn_use_valkyrie_skill` (перебирает активные навыки, выбирает по `Spec.Target` и дальности); (b) **белый список** навыков, которые реально работают у врага (проверить каждый в бою); (c) для остальных - упрощённая замена, собранная автоматически из `Spec` (урон/дальность/AP). Не копировать код навыков.
- Облик: `Skins[SkinID].Brush` на спрайт `body`, затем `Color = #15151c`, `Saturation = 0`, лёгкая прозрачность; все остальные спрайты скрыты (как в `refreshBlackCityVisual`).
- Источник «используемых» валькирий: при старте боя перебрать `::World.getPlayerRoster().getAll()` / тактических игроков и посчитать `isActorValkyrie`. Выставленные в бой = V.

## 8. Настройки
**[проверено]** MSU: `::BattleValkyries.Mod.ModSettings.addPage(...)` и `getSettingValue(id)` (`BV:config/mod_settings.nut`, `BV:config/skin_data.nut`). У нас свой `::BVDemonNight.Mod = ::MSU.Class.Mod(ID, Version, Name)` и своя страница. Читать настройки через обёртку `::BVDemonNight.setting(id)` с дефолтами из конфига.

## 9. Совместимость и сохранения
- Новые классы мировых отрядов и врагов обязаны корректно читаться из старых сохранений (`onDeserialize` как у BV-врагов).
- Удаление мода из сборки не должно ломать сейв: отряды помечены флагом, при отсутствии скрипта игра их выбросит; не хранить в сейве ссылки на наши классы вне отрядов/актёров.
- Не править файлы BV. Только хуки Modern Hooks + собственные скрипты.
- Логи с префиксом `[Demon Night]`, предупреждения вместо исключений в боевых путях.
- Тестовые средства: по образцу `BV:systems/enemy_spawn_test_setup.nut`, `disaster_test_tools.nut` и настройки `DebugForceNight`.

## 10. Структура исходников мода
```
src/
  scripts/!mods_preload/bv-demon-night.nut       точка входа (скелет есть)
  scripts/entity/tactical/enemies/bv_demon_night/  скрипты демонов, Лун, Мудзана, теней
  scripts/entity/world/parties/bv_demon_night_party.nut
  scripts/skills/actives/bv_demon_night/         навыки демонов
  scripts/skills/effects/bv_demon_night/         эффекты и контроллер боя
  scripts/ai/tactical/behaviors/bv_dn_*.nut      поведения ИИ
  bv-demon-night/load.nut                        (скелет есть)
  bv-demon-night/config/                         таблицы (конфиг есть)
  bv-demon-night/systems/                        состояние региона, расписание, спавн
  bv-demon-night/hooks/                          world_state, tactical_state, setupEntity
  gfx/ ...                                       заглушки/арт
```


## Спрайты и упаковка (проверено)
- **[проверено]** Файлы игры распакованы в `D:\BBros_work`; мод-кит с `bbrusher.exe` - `D:\bbkit\bbros\bin`.
- **[проверено]** `bbrusher pack <file.brush> <dir>` требует `sprites.xml` в папке; формат берётся из `bbrusher unpack` готовой кисти.
- **[проверено]** Портреты демонов подготавливает `tools/pack_demon_sprites.py` (38 из 60 спрайтов на 2026-12-09, 97.5 МБ -> 5 МБ).
- **[не проверено]** Как бюст-спрайт встанет по размеру и положению в бою (настройка `DemonSpriteScale` / `DemonSpriteOffsetY`).
