# Кисть спрайтов демонов (bbrusher)

## Что проверено по реальному выводу
- `bbrusher unpack entity_6.brush` пишет в папку распаковки файл **`metadata.xml`** (не `sprites.xml`), рядом PNG.
- Формат: `<brush name="gfx/<лист>.png" version="17">`, внутри `<sprite id offsetY ic width height img [left right top bottom offsetX f f1 f2]/>`.
- Справка `bbrusher pack` требует в папке файл `sprites.xml`. Какое имя принимает `pack` на самом деле, **не проверено**:
  `tools/build_demon_brush.py` пробует `sprites.xml`, затем `metadata.xml`.
- Поля `left/right/top/bottom/offsetX/f*` у кисти демонов не пишутся (у шлемов в `entity_6` их тоже нет); подходят ли
  кисти без них, покажет первый тест.

## Порядок работы (PowerShell, корень репозитория)
1. `py tools\pack_demon_sprites.py --src "портреты\обычные демоны"` - уменьшенные PNG в `build\demon_sprites` (манифест мода не трогает).
2. `py tools\build_demon_brush.py --only clan.10.I` - ПЕРВЫЙ ТЕСТ: один спрайт. Скрипт собирает кисть, проверяет её обратной
   распаковкой, кладёт `brushes\entity_demon_night.brush` и `gfx\entity_demon_night.png` в `mods\demon-night\src`
   и пишет `config\demon_sprites.nut` только с тем, что реально упаковано.
3. Собрать zip мода как обычно, запустить тестовый бой, искать в логе `[Demon Night][Sprite]`.
4. Подобрать `DemonSpriteScale` и `DemonSpriteOffsetY` (`demon_night_config.nut`); `--offset-y N` меняет сдвиг, зашитый в кисть.
5. Если спрайт виден - `py tools\build_demon_brush.py` без `--only` (все найденные).

## Не проверено
- Подхватывает ли игра `brushes\*.brush` и `gfx\*.png` из zip мода сама. Если спрайт не виден и в логе ошибка про brush -
  нужна регистрация кисти из скрипта (пришлите строку из лога).
- Размер бюста в бою (портрет 256 px против тела 140 px).
