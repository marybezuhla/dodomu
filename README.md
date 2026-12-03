# Додому · Dodomu

*a game about coming home to a country at war*

**Українською.** Безкоштовна відкрита RPG від першої особи про сьогоднішню війну в Україні. Героїня прибуває нічним потягом з Перемишля у вигадане місто Суховій. Гра в розробці: зараз є ядро світу (годинник, зерно, місця, люди з розпорядком, тривоги, журнал подій) і квартал біля вокзалу із сірих блоків.

**In English.** A free and open first-person RPG about today's war in Ukraine. The heroine arrives by night train from Przemyśl in Sukhovii, a fictional city. Work in progress: the world core (clock, seed, places, people with daily routines, air raid alerts, event log) and the station quarter in grey blocks.

## Запуск · Running

Godot 4.7 · `game/` · `godot --path game`

Тести ядра світу · World core tests:

```
godot --headless --path game --import
godot --headless --path game -s res://tests/run_tests.gd
```

Знімок кадру · A screenshot: `godot --path game -s res://tools/screenshot.gd -- --time=08:40 --out=shot.png`

## Ліцензія · Licence

GPL-3.0-or-later, без жодних гарантій · with no warranty. [LICENSE](LICENSE), [NOTICE.md](NOTICE.md).

Код написано за допомогою ШІ (Claude, Anthropic) під керівництвом і з тестуванням авторки.
The code was written with AI (Claude, Anthropic), directed and tested by the author.
