# Задание: русская локализация мода Chaos Mind для Battle Brothers

Ты переводишь игровые тексты мода **Chaos Mind** на русский. Работа идёт кусками (`chunk_XX.json`): в каждом куске английские строки и пустое поле `ru`, которое нужно заполнить. Кусков: 7, строк: 773. Остальные моды переводит другой переводчик, их не трогай.

## О чём мод
Мод добавляет легендарное оружие «Разум Хаоса», перки хаоса, Красного Дракона, Чёрный Череп, контракты (армия прошлого, Десятеро, Красный Дракон), алтарь Ледяного Ока и экраны интерфейса с путеводителем. Тон: тёмное фэнтези, угроза и мрачная ирония контрактных диалогов.

## Где взять материалы
Репозиторий публичный. Файлы кусков лежат по адресам (если ты не можешь открывать ссылки, попроси пользователя прислать файлы):
- `https://raw.githubusercontent.com/Eruxosu1/battle-valkyries-ru/main/mods/chaos-mind/dict/chunks/chunk_01.json`
- `https://raw.githubusercontent.com/Eruxosu1/battle-valkyries-ru/main/mods/chaos-mind/dict/chunks/chunk_02.json`
- `https://raw.githubusercontent.com/Eruxosu1/battle-valkyries-ru/main/mods/chaos-mind/dict/chunks/chunk_03.json`
- `https://raw.githubusercontent.com/Eruxosu1/battle-valkyries-ru/main/mods/chaos-mind/dict/chunks/chunk_04.json`
- `https://raw.githubusercontent.com/Eruxosu1/battle-valkyries-ru/main/mods/chaos-mind/dict/chunks/chunk_05.json`
- `https://raw.githubusercontent.com/Eruxosu1/battle-valkyries-ru/main/mods/chaos-mind/dict/chunks/chunk_06.json`
- `https://raw.githubusercontent.com/Eruxosu1/battle-valkyries-ru/main/mods/chaos-mind/dict/chunks/chunk_07.json`

Дополнительно прочитай:
- `https://raw.githubusercontent.com/Eruxosu1/battle-valkyries-ru/main/docs/ADDON_TRANSLATION.md` (правила, главный документ)
- `https://raw.githubusercontent.com/Eruxosu1/battle-valkyries-ru/main/docs/glossary.md` (общие термины)
- `https://raw.githubusercontent.com/Eruxosu1/battle-valkyries-ru/main/docs/names.md` (транслитерация имён)
- `https://raw.githubusercontent.com/Eruxosu1/battle-valkyries-ru/main/mods/chaos-mind/glossary.md` (термины этого мода)
Файлы самого мода лежат в `https://raw.githubusercontent.com/Eruxosu1/battle-valkyries-ru/main/mods/chaos-mind/src/` (смотри, если по `ctx` непонятно, о чём строка).

## Что делать
1. Бери куски по порядку. Для каждого верни **полный валидный JSON** того же формата (UTF-8): все ключи на месте, заполнено только поле `ru`. Один файл на сообщение, без пояснений внутри JSON.
2. Строки не перевода (идентификаторы, служебные тексты, непонятно что это) оставь с пустым `ru`.
3. Одна и та же английская строка переводится одинаково во всех кусках.
4. После всех кусков пришли список «Новые термины» (английский → русский), чтобы я добавил его в glossary.

## Жёсткие правила (проверяет скрипт, при нарушении строка не принимается)
- Не менять и не переставлять: `[color=...]`, `[/color]`, `[p]`, `[/p]`, `[img]...[/img]` (путь к картинке один в один), `{`, `}`, `|`, `\n`, метки `%name%` (`%broname%`, `%employer%`, `%SPEECH_ON%` и т. п.), `%s`, `%d`.
- Числа, `+`, `-`, `%` остаются как в оригинале.
- Нельзя `"` и `\`. Вместо кавычек пиши «ёлочки». Экранированный апостроф (`\'`) в ключе - это обычный апостроф, в переводе он не нужен.
- Фрагменты, оборванные на теге (`Target takes [color=`, `]+8[/color] Fatigue ...`), переводятся как есть, с теми же тегами на тех же концах: код склеивает их с числами и цветом, порядок частей менять нельзя.
- Смысл важнее дословности. Не добавляй того, чего нет в оригинале.

## Особенности этого мода
Часть строк относится к экранам интерфейса (`ui/mods/chaos_mind/*.js`): они короткие, их тексты помещаются в кнопки и окна, поэтому не удлиняй их сверх оригинала. Диалоги контрактов (`%employer%`, `%SPEECH_ON%`) переводи живой разговорной речью.

## Как проверят
Пользователь положит твои файлы в `mods/chaos-mind/dict/chunks/` и запустит `py tools\addon.py check --mod chaos-mind`. Если скрипт найдёт ошибки, он пришлёт тебе список с именем файла и строкой, и ты вернёшь исправленный кусок целиком.
