<div align="center">
  <img src="docs/assets/banner.svg" alt="simple-bspwm — EndeavourOS minimalist matte bspwm rice" width="100%" />

  <br /><br />

  <a href="https://github.com/AyazQurbanov/simple-bspwm/actions/workflows/validate.yml">
    <img src="https://img.shields.io/github/actions/workflow/status/AyazQurbanov/simple-bspwm/validate.yml?branch=main&style=for-the-badge&label=CI%20VALIDATE&color=8fb39d&labelColor=1b1924" alt="CI Validate" />
  </a>
  <img src="https://img.shields.io/badge/WM-BSPWM%20X11-b39bc8?style=for-the-badge&labelColor=1b1924" alt="bspwm X11" />
  <img src="https://img.shields.io/badge/PALETTE-WALLUST%20V3-8ebbc4?style=for-the-badge&labelColor=1b1924" alt="wallust v3" />
  <img src="https://img.shields.io/badge/OS-ENDEAVOUROS%20%2F%20ARCH-2d293b?style=for-the-badge&labelColor=1b1924" alt="EndeavourOS / Arch" />
  <img src="https://img.shields.io/badge/GRUB2-DARK%201080P-373247?style=for-the-badge&labelColor=1b1924" alt="GRUB2 Dark 1080p" />
  <img src="https://img.shields.io/badge/LOCALE-EN%20%2F%20RU-c48292?style=for-the-badge&labelColor=1b1924" alt="EN / RU" />
  <a href="LICENSE">
    <img src="https://img.shields.io/badge/LICENSE-MIT-23202e?style=for-the-badge&labelColor=1b1924" alt="MIT License" />
  </a>

  <p>
    <strong>Строгий, спокойный и максимально простой матовый райс <code>bspwm</code> для EndeavourOS (Arch Linux).</strong><br />
    Углы строго <code>0px</code> · Панель Polybar <code>24px</code> · Динамическая палитра <code>wallust</code> v3 · Экран блокировки <code>i3lock-color</code> · Тёмная тема <code>GRUB2</code> под <code>1920×1080</code>.
  </p>

  <p>
    <a href="#showcase">Превью</a> &nbsp;·&nbsp;
    <a href="#palette">Палитра</a> &nbsp;·&nbsp;
    <a href="#wallust">Wallust v3</a> &nbsp;·&nbsp;
    <a href="#lockscreen">Блокировка</a> &nbsp;·&nbsp;
    <a href="#install">Установка</a> &nbsp;·&nbsp;
    <a href="#grub">GRUB2</a> &nbsp;·&nbsp;
    <a href="#tuning">Настройка</a> &nbsp;·&nbsp;
    <a href="CHEATSHEET.md">Хоткеи</a> &nbsp;·&nbsp;
    <a href="#checklist">Чеклист</a>
  </p>
</div>

---

<h2 id="showcase">Превью (1920×1080 · 16:9)</h2>

### Основная тема `default-purple` (Polybar `24px`, Kitty + Fastfetch, Thunar GTK3, Dunst)

<p align="center">
  <img src="docs/assets/preview-default-purple.png" alt="simple-bspwm default-purple 1920x1080 desktop preview" width="100%" />
</p>

### Динамическая адаптация под обои (`wallust` v3), `Rofi`, `cmus` (ANSI `0..15`) и кириллица

<table>
  <tr>
    <td width="50%" align="center">
      <img src="docs/assets/preview-warm-rofi.png" alt="Warm wallpaper simulation with Rofi wallpaper picker" width="100%" /><br />
      <sub><strong>Тёплые обои (<code>softdark16</code>) + Rofi <code>480px</code></strong> — выбор обоев и <code>[default purple]</code></sub>
    </td>
    <td width="50%" align="center">
      <img src="docs/assets/preview-cmus-ru.png" alt="Kitty with cmus ANSI 0..15 theme and Russian Polybar layout" width="100%" /><br />
      <sub><strong><code>cmus</code> (ANSI <code>0..15</code>) + раскладка <code>ru</code> / <code>пн 21 дек</code></strong></sub>
    </td>
  </tr>
</table>

> [!TIP]
> **Интерактивное превью прямо в браузере (офлайн, без CDN):** откройте локальный файл [`preview/theme-preview.html`](preview/theme-preview.html) на мониторе `1920×1080` и нажмите **`1:1 (F11 / H)`** — можно переключать `default-purple` / `warm-umber` / `night-pine`, режимы `bspwm` / `lock` / `grub`, `rofi`, `dunst`, тени и `en`/`ru` в реальном масштабе.

---

<h2 id="palette">Дизайн-система и палитра</h2>

<p align="center">
  <img src="docs/assets/palette-strip.svg" alt="Default-purple WCAG AA verified palette tokens" width="100%" />
</p>

| Слой | Параметры |
| --- | --- |
| **Геометрия** | Строго `0px` скругления везде (`picom`, `polybar`, `rofi`, `dunst`, `gtk-3.0`/`gtk-4.0`, `GRUB2`), рамки `1px`, отступы `window_gap 10`, `split_ratio 0.52` |
| **Поверхности** | Матовые непрозрачные (`opacity = 1.0`, `blur-method = "none"`), деликатная тень `picom` v12+ (отключается одной строкой) |
| **Верхняя панель** | `Polybar` `24px`, на всю ширину экрана (без островков и powerline-стрелок), разделитель `\|`, справа до 5 модулей (`en/ru \| vol \| [bat] \| date \| time`) |
| **Типографика** | `Liberation Mono` (`kitty`, `polybar`, `rofi`, `dunst`, `GRUB2`) + `IBM Plex Sans` / `Noto Sans` (GTK) — полная чёткая кириллица |
| **Контраст** | Все 15 цветов `default-purple.json` (включая `color8` `5.07:1`) и тёмный текст на акцентах (`color5` `6.97:1`, `color6` `8.30:1`, `color1` `5.74:1`) проверены математически (`WCAG AA >= 4.5:1`) |

---

<h2 id="wallust">Единый динамический пайплайн (<code>wallust</code> v3)</h2>

При смене обоев через `set-wall` (или `Super + w`) `wallust` v3 (`palette = "softdark16"`, `color_space = "lchansi"`, `check_contrast = true`) перегенерирует цвета, а `apply-theme` обновляет всё **без перезапуска X11-сессии**:

| Компонент | Файл / шаблон | Механизм live-обновления |
| --- | --- | --- |
| **bspwm** | `~/.cache/rice/colors.sh` | `bspc config *_border_color` |
| **Polybar** | `~/.config/polybar/colors.ini` | `~/.config/polybar/launch.sh` (мультимонитор + автодетект батареи) |
| **Kitty** | `~/.config/kitty/colors.conf` | `pkill -USR1 -x kitty` (`allow_remote_control no`) |
| **Rofi** | `~/.config/rofi/colors.rasi` | Stateless — подхватывает на следующем запуске |
| **Dunst** | `~/.config/dunst/dunstrc` | `dunstctl reload` |
| **GTK 3 / GTK 4** | `~/.config/gtk-{3.0,4.0}/colors.css` | `@import url("colors.css")` + `adw-gtk3-dark` (`Thunar`) |
| **Xresources** | `~/.Xresources` | `xrdb -merge ~/.Xresources` |
| **cmus** | `~/.config/cmus/dynamic.theme` | ANSI-индексы `0..15` (наследует палитру `kitty` без конфликтов hex) |
| **Экран блокировки** | `~/.local/bin/lock-screen` | Читает `~/.cache/rice/colors.sh` при каждом запуске (`i3lock-color --bar-indicator`) |

> Все цветовые файлы в `dotfiles/` заранее **пререндерены под `default-purple`**, поэтому окружение корректно запускается даже до первого `wallust run`.

### Управление обоями

Положите изображения (`.jpg`, `.jpeg`, `.png`, `.webp`) в `~/Pictures/Wallpapers/`:

```bash
set-wall --pick                     # выбор обоев через rofi (Super + w)
set-wall ~/Pictures/Wallpapers/x.jpg # применить конкретные обои
set-wall --default-purple           # откат на базовую фиолетовую палитру (Super + Shift + p)
```

*(Если положить `~/Pictures/Wallpapers/default-purple.{jpg,png,webp}`, он станет фоном режима `--default-purple`; иначе используется ровный матовый фон `#1b1924`.)*

---

<h2 id="lockscreen">Экран блокировки (<code>i3lock-color</code> + <code>xss-lock</code>)</h2>

<p align="center">
  <img src="docs/assets/preview-lockscreen.png" alt="Minimalist 0px matte lock screen with horizontal bar indicator" width="100%" />
</p>

Скрипт [`dotfiles/.local/bin/lock-screen`](dotfiles/.local/bin/lock-screen) автоматически подхватывает текущую палитру `wallust` из `~/.cache/rice/colors.sh` (или `default-purple`):
- **Строгая геометрия `0px`:** вместо стандартного круглого кольца используется горизонтальный `--bar-indicator` (`420×3px`) без блюра и скруглений.
- **Читаемые цветовые статусы:** ввод клавиш подсвечивается акцентом (`color5`), `Backspace` — песочным (`color3`), проверка — `color6`, ошибка пароля — `color1`.
- **Раскладка и приватность:** показывает текущую раскладку (`US` / `RU`), ставит уведомления `dunst` на паузу на время блокировки и автоматически срабатывает при сне/закрытии крышки через `xss-lock` (`bspwmrc`).
- **Запуск вручную:** `Super + Shift + x`, пункт `lock` в `power-menu` (`Super + Shift + e`), или `lock-screen --wallpaper` (если нужен фон из текущих обоев вместо матовой заливки).

---

<h2 id="install">Установка на чистый EndeavourOS (No Desktop)</h2>

> [!NOTE]
> При установке EndeavourOS выберите **Online → No Desktop**. Если нужна наша тема загрузчика — выберите **GRUB** вместо `systemd-boot`.

### 1. Сеть, база X11 и звук (из TTY после первой загрузки)

```bash
# Если нужен Wi-Fi: nmtui
sudo pacman -Syu --needed git xorg-server xorg-xinit mesa \
  pipewire pipewire-pulse wireplumber xdg-user-dirs

systemctl --user enable --now pipewire pipewire-pulse wireplumber
xdg-user-dirs-update
```

*(Для видеокарт **NVIDIA** дополнительно выполните `nvidia-inst` и перезагрузитесь.)*

### 2. Клонирование и пакеты райса

```bash
git clone https://github.com/AyazQurbanov/simple-bspwm.git ~/simple-bspwm
cd ~/simple-bspwm

# Официальные репозитории (включая bspwm, polybar, xss-lock, xorg-setxkbmap, шрифты)
sudo pacman -S --needed $(grep -vE '^\s*(#|$)' packages.txt)

# AUR (wallust, i3lock-color, tty-clock — на замену i3lock ответьте y)
yay -S --needed $(grep -vE '^\s*(#|$)' aur-packages.txt)
```

*(Все конфиги и скрипты в `LF`. При переносе через ZIP/флешку запускайте `bash install.sh` — он сам выставит `chmod +x`.)*

### 3. Установка dotfiles

```bash
bash install.sh --dry-run   # предпросмотр без изменений в $HOME
bash install.sh             # установка + авто-бэкап в ~/.config-backup-YYYYMMDD-HHMMSS/
```

| Флаг `install.sh` | Назначение |
| --- | --- |
| `--dry-run` | Показать все действия без изменения `$HOME` |
| `--link` | Разложить конфиги симлинками вместо копирования |
| `--install-pkgs` | Установить `packages.txt` + `aur-packages.txt` (`--needed`, без `pacman -Syu`) |
| `--restore-default` | Применить `default-purple` после раскладки файлов |

### 4. Запуск `bspwm`

- **Вариант А — TTY + `startx` (минимум лишнего):**
  ```bash
  cat > ~/.xinitrc <<'EOF'
  #!/bin/sh
  [ -f "$HOME/.Xresources" ] && xrdb -merge "$HOME/.Xresources"
  exec bspwm
  EOF
  chmod +x ~/.xinitrc
  startx
  ```
  *(Автостарт на TTY1: добавьте в `~/.bash_profile` строку `[[ -z $DISPLAY && $XDG_VTNR -eq 1 ]] && exec startx`.)*
- **Вариант Б — экран входа LightDM:**
  ```bash
  sudo pacman -S --needed lightdm lightdm-gtk-greeter
  sudo systemctl enable lightdm
  reboot
  ```
  Выберите сессию **`bspwm`** на экране входа (`install.sh` не трогает `~/.xinitrc` и конфиги DM).

---

<h2 id="grub">Кастомная тёмная тема GRUB2 (1920×1080)</h2>

<p align="center">
  <img src="docs/assets/preview-grub-dark.png" alt="Custom dark matte GRUB2 theme 1920x1080 preview" width="100%" />
</p>

В [`grub/themes/simple-bspwm/`](grub/themes/simple-bspwm/) собрана полностью автономная тёмная тема загрузчика (`background.png` `1920×1080`, 9-slice `0px` рамки, `3px` лавандовый маркер активного пункта, тёмный прогресс-бар таймера `24px`, без громоздких иконок ОС).

> [!IMPORTANT]
> **Проверка загрузчика EndeavourOS:** скрипт работает, если система установлена с **GRUB** (а не `systemd-boot`). На системах с `systemd-boot` он автоматически остановится с предупреждением и ничего не сломает.

```bash
sudo bash grub/install-grub-theme.sh --dry-run   # проверить действия
sudo bash grub/install-grub-theme.sh             # бэкап /etc/default/grub + .pf2 шрифты + grub-mkconfig
sudo bash grub/install-grub-theme.sh --uninstall # отключить тему и пересобрать grub.cfg
```

---

<h2 id="tuning">Тонкая настройка и опциональные утилиты</h2>

<details>
<summary><strong>Развернуть быстрые переключатели (палитра, раскладка, даты, тени, трей, TUI)</strong></summary>

- **Темнее фон для обоев (`softdark16` ↔ `dark16`):** в `~/.config/wallust/wallust.toml` поменяйте `palette = "softdark16"` на `"dark16"` и заново вызовите `set-wall`.
- **Раскладка (`Alt+Shift` ↔ `CapsLock`):** в `~/.config/bspwm/bspwmrc` замените `KB_OPTION="grp:alt_shift_toggle"` на `KB_OPTION="grp:caps_toggle"` и нажмите `Super + Alt + r`.
- **Русские даты в панели (`пн 21 дек`):** в `~/.config/polybar/config.ini` измените `locale = C` на `locale = ru_RU.UTF-8`.
- **Ноль теней (абсолютно плоский режим):** в `~/.config/picom/picom.conf` установите `shadow = false;`.
- **Системный трей (Polybar 3.7+):** добавьте `tray` в конец `modules-right` в `~/.config/polybar/config.ini` (и `launch.sh`).
- **Опциональные TUI-утилиты (не автозапускаются):**
  - `fastfetch` — минималистичный вывод с `res` и ANSI-палитрой.
  - `cmus` — внутри плеера выполните один раз `:colorscheme dynamic`.
  - `tty-clock` — компактные плавающие часы (правило окна уже в `bspwmrc`):
    ```bash
    kitty --class tty-clock -e tty-clock -c -C 5 -t
    ```
  - **Neovim:** чтобы наследовать динамическую ANSI-палитру `kitty` без перезаписи вашей конфигурации, добавьте `vim.o.termguicolors = false`.

</details>

Полная таблица горячих клавиш и CLI-команд: **[`CHEATSHEET.md`](CHEATSHEET.md)**.

---

<h2 id="checklist">Чеклист первого запуска на EndeavourOS и откат</h2>

1. Запустите `bash install.sh --dry-run`, затем `bash install.sh` и убедитесь в отсутствии ошибок.
2. Выберите X11-сессию **`bspwm`** в LightDM/SDDM и проверьте панель `24px` (рабочие столы `1..9`, заголовок, `en`, `vol`, `bat` на ноутбуке, дата, время).
3. Проверьте `Alt + Shift` (`en` ↔ `ru` в баре и ввод кириллицы в `kitty`, `rofi`, `Thunar`).
4. Положите 2–3 тестовых обоев (тёмные, тёплые, светлые) в `~/Pictures/Wallpapers/` и проверьте `Super + w` (`set-wall --pick`) — live-перекрашивание всех компонентов — и откат через `Super + Shift + p` (`--default-purple`).
5. Проверьте скриншоты (`Super + Shift + s`, `Print`), меню питания (`Super + Shift + e`), а при использовании GRUB — `sudo bash grub/install-grub-theme.sh`.

### Полный откат dotfiles

```bash
ls -d ~/.config-backup-*
cp -a ~/.config-backup-YYYYMMDD-HHMMSS/. "$HOME/"
bspc wm -r
```
