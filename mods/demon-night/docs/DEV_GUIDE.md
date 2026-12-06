# Demon Night: как разрабатывать мод (рабочая инструкция)

Цель: не угадывать API. Каждое утверждение о движке помечено статусом:
- **[ПРОВЕРЕНО]** видно в логе игры или в тексте мода (BV, Legends, Chaos Mind);
- **[ПРОВЕРИТЬ]** нет подтверждения, нужна разведка;
- **[ОШИБКА]** уже ломало игру, не повторять.

## 1. Что можно и нельзя прочитать в файлах игры
- Файлы `data/*.dat` и моды-архивы содержат Squirrel в двух видах:
  - **текст** (`.nut`) — у модов Battle Valkyries, Legends, Chaos Mind, Remilia, Aura Power: читаемый источник;
  - **байткод** — ванильные `scripts/*.cnut` внутри `data_*.dat` (`scenario_manager.cnut`, `scenario_test_bed.cnut`): **не читается**, это не источник, а только имена файлов.
- Значит: API ванильного движка берём из (а) текста модов, (б) логов, (в) зондажей (probe), а не из `data_*.dat`.
- `findstr` и `Select-String` не читают `.dat`/`.zip`: для архивов использовать `System.IO.Compression.ZipFile` (см. раздел 6).

## 2. Порядок работы (каждый патч)
1. Разведка: вопрос записан в ТЗ как [ПРОВЕРИТЬ], в коде сделан зондаж или лог-строка.
2. Код: одна механика за патч. Файлы: `scripts/...` (игровой путь) и `bv-demon-night/...` (системы мода).
3. Проверка: скобки, зарезервированные слова (см. раздел 4), `git apply --check`.
4. Сборка zip и `git format-patch`, проверка что патч ложится на `origin/main`.
5. Тест: тренировочный бой. Пришлите лог; по строкам `[Demon Night][...]` решаем следующий шаг.

## 3. Журнал: какие строки смотреть
- Загрузка: `[Demon Night] active`, `Failed to load script file`.
- Зондаж: `[Demon Night][Probe] ...`, `[MoveProbe]`, `[SpawnProbe]`, `[Knockback]`.
- Бой: `[Ambush]`, `[Darkness]`, `[Vision]`, `[Cap]`, `[Stats]`, `[MovePack]`, `[Move]`, `[Ranged]`, `[AI]`.
- Ошибки движка: `Script Error` + строка после неё (та, что с `the index ... does not exist`).
- Конец: `Shutting down engine core` — если его нет, игра зависла или упала.

## 4. Известные ловушки (всё [ОШИБКА], уже ломало игру)
- `base` — зарезервированное слово Squirrel. Не использовать как имя переменной (`demon_stats.nut`, v0.9.7).
- Присваивание несуществующему ключу через точку: `t.Name = ...` на таблице без `Name` → `the index 'Name' does not exist`. Использовать `rawset`.
- Обёртка движкового метода не может добавлять обязательные параметры: `getDefense` с 3 параметрами у класса-потомка → окно «Ошибка мода» (v0.9.8).
- Вызов метода с меньшим числом аргументов, чем ждёт обёртка BV (`getDefense()` без аргументов) → `wrong number of parameters`, корутина ИИ умирает, все юниты стоят (v0.9.10).
- Новое поведение ИИ нужно зарегистрировать в таблице имён (`Const.AI.Behavior.Name`), иначе `the index '96' does not exist`, решения не принимаются (v0.9.15).
- Цикл поиска свободной клетки без лимита зависает на заполненной области (v0.9.14).
- `setTile` НЕ списывает очки действия и НЕ проверяет занятость клетки (два юнита на одной клетке) [ПРОВЕРЕНО, лог].
- Класс `Statistics` нужен демонам на уровне класса: адаптер Battle Valkyries читает его у владельца навыка [ПРОВЕРЕНО частично: ошибки остались в 4 случаях, владелец — таблица навыка, [ПРОВЕРИТЬ]].
- Математика: `::Math.max`, `::Math.abs`, `::Math.min`, `Math.rand` работают [ПРОВЕРЕНО]; `::Math.sqrt` нет [ОШИБКА].

## 5. Подтверждённый API (по логам и модам)
- Тактика: `::Tactical.spawnEntity(script, x, y)` [ПРОВЕРЕНО]; `::Tactical.Entities.getInstancesOfFaction(::Const.Faction.Player)` [ПРОВЕРЕНО]; `::Tactical.getTile(x,y)` [ПРОВЕРЕНО в тексте BV].
- Клетка: `hasNextTile(dir)`, `getNextTile(dir)`, `getDistanceTo`, `getDirectionTo`, `IsEmpty`, `IsVisibleForEntity`, `Level`, `Coords.X/Y` [ПРОВЕРЕНО].
- Актёр: `getTile`, `setTile`, `getActionPoints`, `setActionPoints`, `getHitpoints`, `setHitpoints`, `getHitpointsMax`, `getFlags`, `getSkills`, `setFaction`, `getAIAgent`, `setAIAgent`, `getCurrentProperties` [ПРОВЕРЕНО зондажем].
- Навыки: `getHitchance(target)`, `onVerifyTarget(origin, target)`, `onUse(user, tile)`, `isUsable()`, `attackEntity(user, target, false)` [ПРОВЕРЕНО в тексте Legends/BV].
- Мир: `::World.spawnEntity(party, x, y)`, `::World.getPlayerRoster().getAll()`, `::World.getTime().Days/IsDaytime`, `::World.getNavigator()` [ПРОВЕРЕНО].
- Хуки: `::BVDemonNight.MH.hook(path, function(q){ q.method = @(__original) function(...) {...}; })` [ПРОВЕРЕНО]; для `scripts/entity/tactical/actor` — только с тем же числом обязательных параметров.
- Не работает в этой сборке: `scriptFilesInDirectory` (нельзя перечислить файлы), `::Tactical.Entities` вне боя (`index 'Entities'` в мире).

## 6. Команды, которые работают (PowerShell)
Прочитать текстовый файл из архива мода (без распаковки на диск):
```
Add-Type -AssemblyName System.IO.Compression.FileSystem
$z=[System.IO.Compression.ZipFile]::OpenRead("D:\game2\2\Battle Brothers (2017)\Battle Brothers\data\ИМЯ.zip")
$e=$z.GetEntry("путь/внутри/архива.nut"); $sr=New-Object IO.StreamReader($e.Open(),[Text.Encoding]::UTF8); $t=$sr.ReadToEnd(); $sr.Close(); $z.Dispose()
$t | Out-File -Encoding utf8 "D:\battle-valkyries\bv_search\файл.nut"
```
Поиск по исходникам мода (быстро, без `\"`):
```
findstr /s /i /n /c:"строка1" /c:"строка2" "D:\battle-valkyries\battle-valkyries\*.nut" > "D:\battle-valkyries\bv_search\результат.txt"
```
Список всех текстовых поведений/агентов в модах:
```
Get-ChildItem "D:\battle-valkyries\battle-valkyries-ru\mods" -Recurse -Filter *.nut | Select-Object FullName | Out-File -Encoding utf8 "D:\battle-valkyries\bv_search\text_mods_index.txt"
```

## 7. Чего ещё не знаем (список для разведки)
- Как ИИ выбирает поведение: порядок, `Score`, `BehaviorMult`. Нужен текст `mod_legends/!config/ai.nut` целиком.
- Владелец навыка в адаптере BV (контекст `Table`) — нужен текст `valkyrie_shield_relevance_adapter.nut` около строки 686.
- Почему бой зависает при спавне 15–16 демонов: нужно знать, останавливается ли движок на `Spawned Entity` или на `setTile`.
- Видимость и раскрытие стрелка при выстреле (методы актёра по `[MoveProbe]`-стиль зондажу).
- Правило 5% после исчерпания лимита: минимум шанса в движке.


## 8. Ванильный контейнер навыков (проверено по исходнику `skill_container.nut`)
- Списки: `query(filter, includeHidden, ordered)`, `queryActives()`, `querySortedByOrder(filter)`, `getAllSkillsOfType(filter)`.
- Поиск: `getSkillByID(id)`, `hasSkill(skillOrID)`, `getAllSkillsByID(id)`, `getNumOfSkill(id)`.
- Удаление: `remove(skill)`, `removeByID(id)`, `removeAllByID(id)`, `removeByType(type)`.
- Хуки жизненного цикла: `onTurnStart`, `onRoundEnd`, `onDeath(_fatalityType)`, `onTargetHit`, `onTargetKilled`.
- Статистика мира — `this.World.Statistics` (контейнер, `addFallen`, `getFlags()`). Ошибка `index 'Statistics'` возникает там, где этот объект не виден: см. TACTICS 24.
