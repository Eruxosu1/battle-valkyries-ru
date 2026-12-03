# TESTING: как собрать и проверить мод в игре

## Установка
Нужны: Battle Brothers, Modding Script Hooks, Modern Hooks, MSU, Legends, **Battle Valkyries 4.16.0** (в `data`).
1. Собрать zip: `py tools\pack_demon_night.py --game "D:\game2\2\Battle Brothers (2017)\Battle Brothers"` (положит `mod_bv_demon_night_<версия>.zip` в `data`).
2. Запустить игру (ZOG), в «Mods» включить Demon Night, открыть/начать кампанию.
3. Лог: `Documents\Battle Brothers\log.html` (или рядом с игрой). Искать `[Demon Night]`.

## Этап 0: что проверить
- Без Battle Valkyries в `data`: игра стартует, в логе `Battle Valkyries not found - mod inactive`.
- С Battle Valkyries: в логе `[Demon Night] active, Battle Valkyries 4.16.0`.
- Настройки: меню Mods -> Demon Night (страница с галочками и ползунками).
- Зонд: блок `[Demon Night][Probe] ---- static probe begin/end ----` при старте и `world probe` в кампании; на первом ударе в бою (при включённом Damage meter) - `tactical probe`. **Пришлите эти блоки** - по ним закрываются пометки «проверить».

## Этап 1: сухой прогон расписания
- Включить `Verbose log`, оставить `Dry run`.
- Простоять несколько суток в одном регионе: на ночах 1, 3, 5, ... строки `ATTACK PLANNED night N ... stage ...`.
- `Force night number` = 15: ближайший закат даст `stage S4 ... MUZAN`.
- Уйти в другой биом больше чем на `Hours to leave a region`: `Region changed ... night counter reset`.
- Стоять рядом с городом (не внутри): нападение каждую ночь; в городе: `company is inside a town`.

## Счётчик урона (для баланса)
Включить `Damage meter`, провести обычный бой. Строки `[Demon Night][Meter] round N: HP lethal ... HP ordinary ... biggest hit ... | by skill: Имя[L]=... Имя[o]=...`
`[L]` = источник считается lethal (валькирия/именное оружие), `[o]` = обычный. Если у навыка валькирии стоит `[o]`, значит классификация ошибается - пришлите имя навыка.
