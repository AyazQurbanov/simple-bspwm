# Шпаргалка по хоткеям и командам (`bspwm` / `sxhkd`)

## Приложения и темы

| Комбинация | Действие |
| --- | --- |
| `Super + Return` | Открыть терминал (`kitty`) |
| `Super + d` | Лаунчер приложений (`rofi -show drun`) |
| `Super + e` | Файловый менеджер (`thunar`) |
| `Super + w` | Выбор обоев через `rofi` (`set-wall --pick`) |
| `Super + Shift + p` | Сброс на базовую палитру (`set-wall --default-purple`) |
| `Super + Shift + s` | Скриншот области в буфер обмена (`maim -s` + `xclip`) |
| `Print` | Скриншот экрана в `~/Pictures/Screenshots/` и буфер |
| `Super + Shift + x` | Заблокировать экран (`lock-screen` · `i3lock-color`) |
| `Super + Shift + e` | Меню питания (`power-menu`: lock / logout / suspend / reboot / poweroff) |
| `Alt + Shift` | Переключение раскладки `en` / `ru` (меняется на `CapsLock` в `bspwmrc`) |

## Окна и рабочие столы

| Комбинация | Действие |
| --- | --- |
| `Super + h / j / k / l` | Фокус окна (влево / вниз / вверх / вправо) |
| `Super + Shift + h / j / k / l` | Поменять окна местами |
| `Super + 1..9` | Переключиться на рабочий стол `1..9` |
| `Super + Shift + 1..9` | Перенести активное окно на рабочий стол `1..9` |
| `Super + q` | Закрыть окно (`Super + Shift + q` — принудительно убить) |
| `Super + t` | Режим тайлинга (`tiled`) |
| `Super + Shift + t` | Псевдо-тайлинг (`pseudo_tiled`) |
| `Super + s` | Плавающее окно (`floating`) |
| `Super + f` | Полный экран (`fullscreen`) |
| `Super + m` | Переключить `monocle` (окно на весь рабочий стол) |
| `Super + Alt + h / j / k / l` | Расширить границу окна (`+ Shift` — сжать) |
| `Super + Ctrl + h / j / k / l` | Предвыбор стороны нового окна (`Super + Ctrl + Space` — отмена) |

## Сессия и перезагрузка

| Комбинация | Действие |
| --- | --- |
| `Super + Alt + r` | Перезагрузить `bspwm` (`bspc wm -r`) |
| `Super + Escape` | Перезагрузить конфиг `sxhkd` |

## Основные CLI-команды

```bash
# Сменить обои и перегенерировать всю палитру
set-wall ~/Pictures/Wallpapers/photo.jpg

# Выбрать обои через rofi (включает [default purple])
set-wall --pick

# Вернуть базовую фиолетовую палитру
set-wall --default-purple

# Заблокировать экран вручную (адаптируется под текущую палитру wallust)
lock-screen

# Принудительно обновить живые компоненты из текущего кэша
apply-theme

# Компактные плавающие часы (опционально)
kitty --class tty-clock -e tty-clock -c -C 5 -t

# Внутри cmus (один раз включить динамическую ANSI-тему)
:colorscheme dynamic
```
