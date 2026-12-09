# Спрайты демонов (TZ 8)

Демон рисуется портретом-бюстом своего профиля. Мод **ничего не предполагает**: используются только спрайты из
`bv-demon-night/config/demon_sprites.nut` (его создаёт `tools/pack_demon_sprites.py`). Нет спрайта - остаётся
графика зомби-рыцаря. Порядок подбора: свой уровень -> ниже (III -> II -> I) -> дикий спрайт семьи -> зомби.

## Инструменты и пути (проверено по README мод-кита и странице автора)

- `D:\BBros_work` - распакованные файлы игры (`data_001.dat` - это zip). Там `scripts\`, `brushes\`, `gfx\`.
- `D:\bbkit\bbros\bin` - мод-кит Адама Милазцо (версия 9): `bbrusher.exe` (распаковка и сборка `.brush`),
  `bbsq.exe`, `sq.exe`, `nutcracker.exe`. Страница: http://www.adammil.net/blog/v133_Battle_Brothers_mod_kit.html
- `.brush` лежит в `brushes\`, лист спрайтов (png) - в `gfx\` (родитель папки с `.brush`).

## bbrusher (из usage и ответов автора)

    bbrusher unpack [--gfxPath <dir>] <file.brush> [<outputDirectory>]
    bbrusher pack   [--gfxPath <dir>] <file.brush> <inputDirectory>

`pack` собирает все PNG из `inputDirectory` в лист спрайтов и пишет `file.brush`; в папке **обязателен файл
`sprites.xml`** с описанием картинок. Лист пишется в `gfx\` рядом (или в `--gfxPath`). Пути с пробелами - в кавычках.
Формат `sprites.xml` берётся из распаковки готовой кисти (`bbrusher unpack ...`): сначала распаковать любую
`entity_*.brush`, посмотреть `sprites.xml`, затем собрать свою по образцу.

## Имена файлов портретов (папка `портреты\обычные демоны`)

Дикие - в подпапке `дикие демоны`; клан I `Демон №07 ...`; II `Пробуждение - Демон №07 ...`;
III `Эволюция - Демон №07 ...` (опечатка `Эвалюция` тоже распознаётся).

Спрайты в движке: `bust_dn_wild_<семья>`, `bust_dn_clan<NN>_<i|ii|iii>`. Масштаб и сдвиг:
`DemonSpriteScale`, `DemonSpriteOffsetY` в `demon_night_config.nut`. Образец кода: `chaos_mind_red_dragon.nut`
(`body.setBrush(...)`, прочие слои скрыты, пустой `onUpdateInjuryLayer`) - так же сделан наш демон.
